import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/primary_button.dart';
import 'sale_providers.dart';

/// Prototype `sok` screen: no header, lime tick, totals card and next steps.
class SaleSuccessScreen extends ConsumerWidget {
  const SaleSuccessScreen({super.key, required this.saleId});

  final String saleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(saleDetailProvider(saleId));
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorState(
            message: AppStrings.somethingWentWrong,
            onRetry: () => ref.invalidate(saleDetailProvider(saleId)),
          ),
          data: (sale) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              64,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            children: [
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lime,
                  ),
                  child: const Text(
                    '✓',
                    style: TextStyle(
                      fontSize: 44,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.saleSuccess,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${AppStrings.invoiceNo} ${sale.invoiceNo}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Column(
                  children: [
                    _row(
                      context,
                      AppStrings.selectCustomer,
                      Text(
                        sale.customerName ?? AppStrings.walkInCustomer,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    _row(
                      context,
                      AppStrings.grandTotal,
                      AmountText(
                        amount: sale.totalAmount,
                        emphasize: true,
                        colorBySign: false,
                      ),
                    ),
                    _row(
                      context,
                      AppStrings.received,
                      AmountText(
                        amount: sale.paidAmount,
                        emphasize: true,
                        colorBySign: false,
                      ),
                    ),
                    _row(
                      context,
                      AppStrings.dueAmount,
                      AmountText(
                        amount: sale.dueAmount,
                        emphasize: true,
                        colorBySign: false,
                        color: sale.dueAmount > 0 ? AppColors.error : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: AppStrings.shareBill,
                onPressed: () =>
                    AppSnackbar.success(context, AppStrings.shareBillStub),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () => context.go('/sales/new'),
                child: const Text(AppStrings.newSale),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () => context.go('/home'),
                child: const Text(AppStrings.backToDashboard),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => context.go('/sales/${sale.id}'),
                child: const Text(AppStrings.viewSale),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, Widget value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(child: value),
        ],
      ),
    );
  }
}
