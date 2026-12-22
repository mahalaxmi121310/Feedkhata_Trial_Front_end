import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../customers/presentation/widgets/receive_payment_sheet.dart';
import '../../../payments/presentation/payment_providers.dart';
import '../../../suppliers/presentation/widgets/pay_supplier_sheet.dart';
import '../book_providers.dart';
import 'credit_book_tile.dart';

class CreditBookTab extends ConsumerWidget {
  const CreditBookTab({super.key});

  Future<void> _receivePayment(
    BuildContext context,
    WidgetRef ref,
    String customerId,
    double dueAmount,
  ) async {
    final due = NumberUtils.roundMoney(dueAmount);
    if (due <= 0) return;

    final success = await ReceivePaymentSheet.show(
      context,
      ref: ref,
      customerId: customerId,
      dueAmount: due,
    );
    if (success != true || !context.mounted) return;

    invalidateAfterPaymentMutation(ref, customerId: customerId);
    if (!context.mounted) return;
    AppSnackbar.success(context, AppStrings.paymentReceived);
  }

  Future<void> _paySupplier(
    BuildContext context,
    WidgetRef ref,
    String supplierId,
    double payableAmount,
  ) async {
    final payable = NumberUtils.roundMoney(payableAmount);
    if (payable <= 0) return;

    final success = await PaySupplierSheet.show(
      context,
      ref: ref,
      supplierId: supplierId,
      payableAmount: payable,
    );
    if (success != true || !context.mounted) return;

    invalidateAfterPaymentMutation(ref, supplierId: supplierId);
    if (!context.mounted) return;
    AppSnackbar.success(context, AppStrings.paymentPaid);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(creditBookProvider);
    final notifier = ref.read(creditBookProvider.notifier);

    if (state.isLoading && state.items.isEmpty && state.errorMessage == null) {
      return const LoadingView();
    }

    if (state.errorMessage != null && state.items.isEmpty) {
      return ErrorState(
        message: state.errorMessage!,
        onRetry: notifier.refresh,
      );
    }

    if (!state.isLoading && state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: notifier.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.5,
              child: const EmptyState(
                message: AppStrings.noCreditDues,
                emoji: '🎉',
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xxl,
        ),
        itemCount: state.items.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HeroCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const HeroLabel(AppStrings.customerDues),
                          HeroValue(amount: state.totalDue),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const HeroLabel(AppStrings.supplierPayables),
                          HeroValue(amount: state.totalPayables),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final item = state.items[index - 1];
          final isSupplier = item.partyType == 'supplier';
          return CreditBookTile(
            isFirst: index == 1,
            isLast: index == state.items.length,
            item: item,
            onTap: () => context.push(
              isSupplier
                  ? '/more/suppliers/${item.partyId}'
                  : '/more/customers/${item.partyId}',
            ),
            onRecordPayment: () => isSupplier
                ? _paySupplier(context, ref, item.partyId, item.amount)
                : _receivePayment(context, ref, item.partyId, item.amount),
          );
        },
      ),
    );
  }
}
