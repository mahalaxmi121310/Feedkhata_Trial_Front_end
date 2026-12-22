import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/models/app_user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/books/presentation/books_screen.dart';
import '../../features/customers/presentation/customer_detail_screen.dart';
import '../../features/customers/presentation/customer_form_screen.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/products/presentation/product_detail_screen.dart';
import '../../features/products/presentation/product_form_screen.dart';
import '../../features/products/presentation/stock_screen.dart';
import '../../features/purchases/presentation/purchase_detail_screen.dart';
import '../../features/purchases/presentation/purchase_form_screen.dart';
import '../../features/purchases/presentation/purchases_screen.dart';
import '../../features/reports/presentation/batch_wise_sales_report_screen.dart';
import '../../features/reports/presentation/dues_report_screen.dart';
import '../../features/reports/presentation/low_stock_report_screen.dart';
import '../../features/reports/presentation/profit_report_screen.dart';
import '../../features/reports/presentation/purchase_summary_report_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/reports/presentation/sales_summary_report_screen.dart';
import '../../features/reports/presentation/stock_valuation_report_screen.dart';
import '../../features/reports/presentation/top_customers_report_screen.dart';
import '../../features/reports/presentation/top_products_report_screen.dart';
import '../../features/sales/presentation/new_sale_screen.dart';
import '../../features/sales/presentation/sale_detail_screen.dart';
import '../../features/sales/presentation/sale_success_screen.dart';
import '../../features/sales/presentation/sales_screen.dart';
import '../../features/settings/presentation/more_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/suppliers/presentation/supplier_detail_screen.dart';
import '../../features/suppliers/presentation/supplier_form_screen.dart';
import '../../features/suppliers/presentation/suppliers_screen.dart';
import 'scaffold_with_nav.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Notifies [GoRouter] when auth session changes.
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(this._ref) {
    _ref.listen<AsyncValue<AppUser?>>(authControllerProvider, (previous, next) {
      notifyListeners();
    });
  }

  final Ref _ref;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      final loggingIn = loc == '/login';
      final onSplash = loc == '/splash';

      // Session still restoring.
      if (auth.isLoading) {
        return onSplash ? null : '/splash';
      }

      // Unexpected restore failure → treat as logged out.
      if (auth.hasError) {
        return loggingIn ? null : '/login';
      }

      final isAuthenticated = auth.asData?.value != null;

      if (!isAuthenticated) {
        return loggingIn ? null : '/login';
      }

      if (loggingIn || onSplash) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNav(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/sales',
                builder: (context, state) => const SalesScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => NewSaleScreen(
                      initialCustomerId:
                          state.uri.queryParameters['customerId'],
                    ),
                    routes: [
                      GoRoute(
                        path: 'success/:saleId',
                        builder: (context, state) => SaleSuccessScreen(
                          saleId: state.pathParameters['saleId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: ':saleId',
                    builder: (context, state) => SaleDetailScreen(
                      saleId: state.pathParameters['saleId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/purchases',
                builder: (context, state) => const PurchasesScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => PurchaseFormScreen(
                      initialSupplierId:
                          state.uri.queryParameters['supplierId'],
                    ),
                  ),
                  GoRoute(
                    path: ':purchaseId',
                    builder: (context, state) => PurchaseDetailScreen(
                      purchaseId: state.pathParameters['purchaseId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => PurchaseFormScreen(
                          purchaseId: state.pathParameters['purchaseId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stock',
                builder: (context, state) => const StockScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const ProductFormScreen(),
                  ),
                  GoRoute(
                    path: ':productId',
                    builder: (context, state) => ProductDetailScreen(
                      productId: state.pathParameters['productId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => ProductFormScreen(
                          productId: state.pathParameters['productId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'customers',
                    builder: (context, state) => const CustomersScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => CustomerFormScreen(
                          popWithIdOnCreate:
                              state.uri.queryParameters['returnId'] == '1',
                        ),
                      ),
                      GoRoute(
                        path: ':customerId',
                        builder: (context, state) => CustomerDetailScreen(
                          customerId: state.pathParameters['customerId']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            builder: (context, state) => CustomerFormScreen(
                              customerId:
                                  state.pathParameters['customerId'],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'suppliers',
                    builder: (context, state) => const SuppliersScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) =>
                            const SupplierFormScreen(),
                      ),
                      GoRoute(
                        path: ':supplierId',
                        builder: (context, state) => SupplierDetailScreen(
                          supplierId: state.pathParameters['supplierId']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            builder: (context, state) => SupplierFormScreen(
                              supplierId:
                                  state.pathParameters['supplierId'],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'books',
                    builder: (context, state) => BooksScreen(
                      initialTab: state.uri.queryParameters['tab'],
                    ),
                  ),
                  GoRoute(
                    path: 'reports',
                    builder: (context, state) => const ReportsScreen(),
                    routes: [
                      GoRoute(
                        path: 'sales-summary',
                        builder: (context, state) =>
                            const SalesSummaryReportScreen(),
                      ),
                      GoRoute(
                        path: 'purchase-summary',
                        builder: (context, state) =>
                            const PurchaseSummaryReportScreen(),
                      ),
                      GoRoute(
                        path: 'profit',
                        builder: (context, state) =>
                            const ProfitReportScreen(),
                      ),
                      GoRoute(
                        path: 'top-products',
                        builder: (context, state) =>
                            const TopProductsReportScreen(),
                      ),
                      GoRoute(
                        path: 'top-customers',
                        builder: (context, state) =>
                            const TopCustomersReportScreen(),
                      ),
                      GoRoute(
                        path: 'dues',
                        builder: (context, state) =>
                            const DuesReportScreen(),
                      ),
                      GoRoute(
                        path: 'low-stock',
                        builder: (context, state) =>
                            const LowStockReportScreen(),
                      ),
                      GoRoute(
                        path: 'stock-valuation',
                        builder: (context, state) =>
                            const StockValuationReportScreen(),
                      ),
                      GoRoute(
                        path: 'batch-wise-sales',
                        builder: (context, state) =>
                            const BatchWiseSalesReportScreen(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const SettingsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
