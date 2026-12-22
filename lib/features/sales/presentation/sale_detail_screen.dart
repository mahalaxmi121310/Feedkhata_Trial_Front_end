import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/payment_mode_chip.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../domain/models/sale.dart';
import 'sale_providers.dart';
import 'widgets/sale_detail_item_card.dart';
import 'widgets/sale_detail_totals.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class SaleDetailScreen extends ConsumerStatefulWidget {
  const SaleDetailScreen({super.key, required this.saleId});

  final String saleId;

  @override
  ConsumerState<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends ConsumerState<SaleDetailScreen> {
  bool _voiding = false;
  bool _profitExpanded = false;

  Future<void> _voidSale(Sale sale) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.voidSaleConfirmTitle,
      message: AppStrings.voidSaleConfirmMessage,
      confirmLabel: AppStrings.voidSale,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _voiding = true);
    try {
      await ref.read(saleRepositoryProvider).voidSale(sale.id);
      if (!mounted) return;
      invalidateAfterSaleMutation(
        ref,
        saleId: sale.id,
        customerId: sale.customerId,
      );
      AppSnackbar.success(context, AppStrings.saleVoided);
      context.pop();
    } on AppException catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e.userMessage);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, AppStrings.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _voiding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(saleDetailProvider(widget.saleId));

    return Scaffold(
      appBar: GradientAppBar(title: const Text(AppStrings.saleDetail)),
      body: async.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorState(
          message: error is AppException
              ? error.userMessage
              : AppStrings.somethingWentWrong,
          onRetry: () =>
              ref.invalidate(saleDetailProvider(widget.saleId)),
        ),
        data: (sale) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(saleDetailProvider(widget.saleId));
            await ref.read(saleDetailProvider(widget.saleId).future);
          },
          child: _SaleDetailBody(
            sale: sale,
            voiding: _voiding,
            profitExpanded: _profitExpanded,
            onToggleProfit: () =>
                setState(() => _profitExpanded = !_profitExpanded),
            onShare: () =>
                AppSnackbar.success(context, AppStrings.shareBillStub),
            onVoid: sale.isVoided ? null : () => _voidSale(sale),
          ),
        ),
      ),
    );
  }
}

class _SaleDetailBody extends StatelessWidget {
  const _SaleDetailBody({
    required this.sale,
    required this.voiding,
    required this.profitExpanded,
    required this.onToggleProfit,
    required this.onShare,
    required this.onVoid,
  });

  final Sale sale;
  final bool voiding;
  final bool profitExpanded;
  final VoidCallback onToggleProfit;
  final VoidCallback onShare;
  final VoidCallback? onVoid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sale.invoiceNo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (sale.isVoided)
                    const StatusBadge(kind: StatusBadgeKind.voided)
                  else
                    PaymentModeChip(mode: sale.paymentMode),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${sale.saleDate != null ? DateFormatter.format(sale.saleDate!) : AppStrings.emDash}'
                ' · '
                '${sale.customerName?.isNotEmpty == true ? sale.customerName! : AppStrings.walkInCustomer}',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const SectionHeader(
          title: AppStrings.items,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final item in sale.items) ...[
          SaleDetailItemCard(item: item),
          const SizedBox(height: AppSpacing.sm),
        ],
        SaleDetailTotals(
          sale: sale,
          profitExpanded: profitExpanded,
          onToggleProfit: onToggleProfit,
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: AppStrings.shareBill,
          onPressed: onShare,
        ),
        if (onVoid != null) ...[
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: AppStrings.voidSale,
            destructive: true,
            isLoading: voiding,
            onPressed: onVoid,
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}
