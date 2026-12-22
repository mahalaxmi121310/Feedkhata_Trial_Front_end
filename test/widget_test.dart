import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:feedkhata/core/constants/app_strings.dart';
import 'package:feedkhata/core/domain/paged_result.dart';
import 'package:feedkhata/core/domain/payment_mode.dart';
import 'package:feedkhata/core/domain/product_unit.dart';
import 'package:feedkhata/core/errors/app_exception.dart';
import 'package:feedkhata/core/network/token_storage.dart';
import 'package:feedkhata/features/auth/domain/auth_repository.dart';
import 'package:feedkhata/features/auth/domain/models/app_user.dart';
import 'package:feedkhata/features/auth/domain/models/auth_tokens.dart';
import 'package:feedkhata/features/auth/presentation/auth_providers.dart';
import 'package:feedkhata/features/dashboard/domain/dashboard_repository.dart';
import 'package:feedkhata/features/dashboard/domain/models/dashboard_data.dart';
import 'package:feedkhata/features/dashboard/presentation/dashboard_providers.dart';
import 'package:feedkhata/features/products/domain/models/batch.dart';
import 'package:feedkhata/features/products/domain/models/product.dart';
import 'package:feedkhata/features/products/domain/models/stock_adjustment_draft.dart';
import 'package:feedkhata/features/products/domain/models/stock_history_entry.dart';
import 'package:feedkhata/features/products/domain/product_repository.dart';
import 'package:feedkhata/features/products/presentation/product_providers.dart';
import 'package:feedkhata/features/purchases/domain/models/purchase.dart';
import 'package:feedkhata/features/purchases/domain/models/purchase_draft.dart';
import 'package:feedkhata/features/purchases/domain/purchase_repository.dart';
import 'package:feedkhata/features/purchases/presentation/purchase_providers.dart';
import 'package:feedkhata/features/sales/domain/models/sale.dart';
import 'package:feedkhata/features/sales/domain/models/sale_draft.dart';
import 'package:feedkhata/features/sales/domain/sale_repository.dart';
import 'package:feedkhata/features/sales/presentation/sale_providers.dart';
import 'package:feedkhata/features/settings/domain/models/shop_settings.dart';
import 'package:feedkhata/features/settings/domain/settings_repository.dart';
import 'package:feedkhata/features/settings/presentation/settings_providers.dart';
import 'package:feedkhata/main.dart';

const _testEmail = 'owner@test.local';
const _testPassword = 'test-password';

class _FakeTokenStorage extends TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<String?> getAccessToken() async => _access;

  @override
  Future<String?> getRefreshToken() async => _refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }

  @override
  Future<bool> hasToken() async => _access != null && _access!.isNotEmpty;
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthTokens> login({
    required String username,
    required String password,
  }) async {
    if (username.trim().toLowerCase() != _testEmail ||
        password != _testPassword) {
      throw const UnauthorizedException(
        message: AppStrings.loginInvalidCredentials,
      );
    }
    return const AuthTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
      tokenType: 'bearer',
      expiresIn: 1800,
    );
  }

  @override
  Future<void> logout({required String refreshToken}) async {}

  @override
  Future<AuthTokens> refresh({required String refreshToken}) async {
    return const AuthTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
      expiresIn: 1800,
    );
  }

  @override
  Future<AppUser> me() async {
    return const AppUser(
      id: 'owner',
      email: _testEmail,
      name: 'Shop Owner',
    );
  }
}

class _FakeSettingsRepository implements SettingsRepository {
  static const settings = ShopSettings(
    name: 'Test Feed Shop',
    ownerName: 'Shop Owner',
    language: 'en',
  );

  @override
  Future<ShopSettings> getSettings() async => settings;

  @override
  Future<ShopSettings> updateSettings(ShopSettings settings) async => settings;
}

class _FakeDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardData> getDashboard() async => const DashboardData();
}

PagedResult<T> _emptyPage<T>() {
  return PagedResult<T>(items: <T>[], page: 1, limit: 20, total: 0);
}

class _FakeSaleRepository implements SaleRepository {
  @override
  Future<PagedResult<Sale>> list({
    int page = 1,
    int limit = 20,
    DateTime? from,
    DateTime? to,
    PaymentMode? paymentMode,
    String? customerId,
  }) async =>
      _emptyPage<Sale>();

  @override
  Future<Sale> preview(SaleDraft draft) => throw UnimplementedError();

  @override
  Future<Sale> create(SaleDraft draft, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<Sale> getById(String saleId) => throw UnimplementedError();

  @override
  Future<void> voidSale(String saleId) => throw UnimplementedError();
}

class _FakePurchaseRepository implements PurchaseRepository {
  @override
  Future<PagedResult<Purchase>> list({
    int page = 1,
    int limit = 20,
    DateTime? from,
    DateTime? to,
    String? supplierId,
    PaymentMode? paymentMode,
  }) async =>
      _emptyPage<Purchase>();

  @override
  Future<Purchase> create(
    PurchaseDraft draft, {
    required String idempotencyKey,
  }) =>
      throw UnimplementedError();

  @override
  Future<Purchase> getById(String purchaseId) => throw UnimplementedError();

  @override
  Future<Purchase> update(String purchaseId, PurchaseDraft draft) =>
      throw UnimplementedError();

  @override
  Future<void> delete(String purchaseId) => throw UnimplementedError();
}

class _FakeProductRepository implements ProductRepository {
  @override
  Future<PagedResult<Product>> list({
    String? search,
    int page = 1,
    int limit = 20,
  }) async =>
      _emptyPage<Product>();

  @override
  Future<Product> create({
    required String name,
    String? brand,
    ProductUnit unit = ProductUnit.bag,
    double lowStockLimit = 0,
  }) =>
      throw UnimplementedError();

  @override
  Future<Product> getById(String productId) => throw UnimplementedError();

  @override
  Future<Product> update({
    required String productId,
    required String name,
    String? brand,
    ProductUnit unit = ProductUnit.bag,
    double lowStockLimit = 0,
  }) =>
      throw UnimplementedError();

  @override
  Future<List<Batch>> batches({required String productId, bool? active}) =>
      throw UnimplementedError();

  @override
  Future<Product> updateStatus({
    required String productId,
    required bool isActive,
  }) =>
      throw UnimplementedError();

  @override
  Future<List<StockHistoryEntry>> stockHistory(String productId) =>
      throw UnimplementedError();

  @override
  Future<StockHistoryEntry> createAdjustment(StockAdjustmentDraft draft) =>
      throw UnimplementedError();
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('login → home → logout flow', (WidgetTester tester) async {
    final storage = _FakeTokenStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
          dashboardRepositoryProvider.overrideWithValue(
            _FakeDashboardRepository(),
          ),
          saleRepositoryProvider.overrideWithValue(_FakeSaleRepository()),
          purchaseRepositoryProvider.overrideWithValue(
            _FakePurchaseRepository(),
          ),
          productRepositoryProvider.overrideWithValue(_FakeProductRepository()),
        ],
        child: const FeedkhataApp(),
      ),
    );

    await _settle(tester);

    expect(find.text(AppStrings.loginButton), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      _testEmail,
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      _testPassword,
    );

    await tester.tap(find.text(AppStrings.loginButton));
    await _settle(tester);

    expect(await storage.hasToken(), isTrue);
    expect(find.text(AppStrings.home), findsWidgets);
    expect(find.text(AppStrings.more), findsOneWidget);

    await tester.tap(find.text(AppStrings.more));
    await tester.pumpAndSettle();

    expect(find.text('Test Feed Shop'), findsOneWidget);
    expect(find.text('Shop Owner'), findsOneWidget);

    final logoutButton = find.widgetWithText(OutlinedButton, AppStrings.logout);
    await tester.scrollUntilVisible(
      logoutButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.logoutConfirm), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.logout));
    await _settle(tester);

    expect(await storage.hasToken(), isFalse);
    expect(find.text(AppStrings.loginButton), findsOneWidget);
  });

  testWidgets('wrong credentials stay on login with error', (
    WidgetTester tester,
  ) async {
    final storage = _FakeTokenStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        ],
        child: const FeedkhataApp(),
      ),
    );
    await _settle(tester);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      _testEmail,
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-password');
    await tester.tap(find.text(AppStrings.loginButton));
    await _settle(tester);

    expect(await storage.hasToken(), isFalse);
    expect(find.text(AppStrings.loginButton), findsOneWidget);
    expect(find.text(AppStrings.loginInvalidCredentials), findsOneWidget);
  });
}
