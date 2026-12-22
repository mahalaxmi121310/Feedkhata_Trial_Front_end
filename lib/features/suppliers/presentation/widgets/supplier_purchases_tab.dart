import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/payment_mode_chip.dart';
import '../supplier_providers.dart';

class SupplierPurchasesTab extends ConsumerWidget {
  const SupplierPurchasesTab({super.key, required this.supplierId});

  final String supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(supplierPurchasesProvider(supplierId));

    return async.when(
      loading: () => const LoadingView(),
      error: (error, _) => ErrorState(
        message: error is AppException
            ? error.userMessage
            : AppStrings.somethingWentWrong,
        onRetry: () {
          ref.invalidate(supplierDetailProvider(supplierId));
          ref.invalidate(supplierPurchasesProvider(supplierId));
        },
      ),
      data: (purchases) {
        Future<void> refresh() async {
          ref.invalidate(supplierDetailProvider(supplierId));
          ref.invalidate(supplierPurchasesProvider(supplierId));
          await Future.wait([
            ref.read(supplierDetailProvider(supplierId).future),
            ref.read(supplierPurchasesProvider(supplierId).future),
          ]);
        }

        if (purchases.isEmpty) {
          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height *
                      AppSizes.emptyListFraction,
                  child: const EmptyState(
                    message: AppStrings.noPurchasesForSupplier,
                    emoji: '🛒',
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: purchases.length,
            itemBuilder: (context, index) {
              final purchase = purchases[index];
              final title = purchase.invoiceNo?.isNotEmpty == true
                  ? purchase.invoiceNo!
                  : purchase.id;
              return GroupedRow(
                isFirst: index == 0,
                isLast: index == purchases.length - 1,
                child: ListRow(
                  title: title,
                  subtitle: purchase.purchaseDate != null
                      ? DateFormatter.format(purchase.purchaseDate!)
                      : AppStrings.emDash,
                  trailingText: CurrencyFormatter.format(purchase.totalAmount),
                  trailingTag: PaymentModeChip(mode: purchase.paymentMode),
                  onTap: () => context.push('/purchases/${purchase.id}'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
