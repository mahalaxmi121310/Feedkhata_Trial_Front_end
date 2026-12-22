import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/number_utils.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/payment_mode_chip.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../products/domain/models/batch.dart';
import '../domain/models/purchase.dart';
import '../domain/models/purchase_item.dart';
import 'purchase_providers.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class PurchaseDetailScreen extends ConsumerStatefulWidget {
  const PurchaseDetailScreen({super.key, required this.purchaseId});

  final String purchaseId;

  @override
  ConsumerState<PurchaseDetailScreen> createState() =>
      _PurchaseDetailScreenState();
}

class _PurchaseDetailScreenState extends ConsumerState<PurchaseDetailScreen> {
  bool _deleting = false;

  Future<void> _showBatchSoldDialog() {
    return ConfirmDialog.info(
      context,
      title: AppStrings.cannotModifyPurchaseTitle,
      message: AppStrings.cannotModifyPurchaseMessage,
    );
  }

  Future<void> _delete(Purchase purchase) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.deletePurchase,
      message: AppStrings.deletePurchaseMessage,
      confirmLabel: AppStrings.delete,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _deleting = true);
    try {
      await ref.read(purchaseRepositoryProvider).delete(purchase.id);
      if (!mounted) return;
      invalidateAfterPurchaseMutation(
        ref,
        purchaseId: purchase.id,
        supplierId: purchase.supplierId,
      );
      AppSnackbar.success(context, AppStrings.purchaseDeleted);
      context.pop();
    } on BusinessException catch (e) {
      if (!mounted) return;
      if (e.code == BusinessException.batchAlreadySold) {
        await _showBatchSoldDialog();
        ref.invalidate(purchaseDetailProvider(widget.purchaseId));
      } else {
        AppSnackbar.showErrorFromException(context, e);
      }
    } on AppException catch (e) {
      if (!mounted) return;
      AppSnackbar.error(context, e.userMessage);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, AppStrings.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(purchaseDetailProvider(widget.purchaseId));

    return Scaffold(
      appBar: GradientAppBar(title: const Text(AppStrings.purchaseDetail)),
      body: async.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorState(
          message: error is AppException
              ? error.userMessage
              : AppStrings.somethingWentWrong,
          onRetry: () =>
              ref.invalidate(purchaseDetailProvider(widget.purchaseId)),
        ),
        data: (purchase) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(purchaseDetailProvider(widget.purchaseId));
            await ref.read(purchaseDetailProvider(widget.purchaseId).future);
          },
          child: _PurchaseDetailBody(
            purchase: purchase,
            deleting: _deleting,
            onEdit: purchase.canModify
                ? () => context.push('/purchases/${purchase.id}/edit')
                : null,
            onDelete: purchase.canModify ? () => _delete(purchase) : null,
          ),
        ),
      ),
    );
  }
}

class _PurchaseDetailBody extends StatelessWidget {
  const _PurchaseDetailBody({
    required this.purchase,
    required this.deleting,
    required this.onEdit,
    required this.onDelete,
  });

  final Purchase purchase;
  final bool deleting;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  String _productNameFor(Batch batch) {
    for (final item in purchase.items) {
      if (item.productId == batch.productId &&
          item.productName?.isNotEmpty == true) {
        return item.productName!;
      }
    }
    return batch.productId;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = NumberUtils.roundMoney(purchase.dueAmount);
    final invoice = purchase.invoiceNo?.isNotEmpty == true
        ? purchase.invoiceNo!
        : purchase.id;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        HeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: HeroTitle(invoice)),
                  if (due > 0)
                    const TagPill(
                      text: AppStrings.statusDue,
                      color: AppColors.lime,
                    ),
                ],
              ),
              HeroLabel(
                '${purchase.supplierName?.isNotEmpty == true ? purchase.supplierName! : AppStrings.emDash}'
                ' · '
                '${purchase.purchaseDate != null ? DateFormatter.format(purchase.purchaseDate!) : AppStrings.emDash}',
              ),
              const SizedBox(height: 8),
              const HeroLabel(AppStrings.total),
              HeroValue(amount: purchase.totalAmount),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const SectionHeader(
          title: AppStrings.items,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final item in purchase.items) ...[
          _PurchaseItemCard(item: item),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (purchase.batches.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          const SectionHeader(
            title: AppStrings.createdBatches,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final batch in purchase.batches) ...[
            _PurchaseBatchCard(
              batch: batch,
              productName: _productNameFor(batch),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
        AppCard(
          child: Column(
            children: [
              _row(
                context,
                AppStrings.grandTotal,
                AmountText(
                  amount: purchase.totalAmount,
                  emphasize: true,
                  colorBySign: false,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _row(
                context,
                AppStrings.paidAmount,
                Text(CurrencyFormatter.format(purchase.paidAmount)),
              ),
              const SizedBox(height: AppSpacing.sm),
              _row(
                context,
                AppStrings.payableAmount,
                AmountText(amount: due, colorBySign: due > 0),
              ),
              const Divider(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.paymentMode,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PaymentModeChip(mode: purchase.paymentMode),
                ],
              ),
              if (purchase.note != null &&
                  purchase.note!.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppStrings.note,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(purchase.note!),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: AppStrings.editPurchase,
          icon: Icons.edit_outlined,
          onPressed: onEdit,
        ),
        const SizedBox(height: AppSpacing.sm),
        PrimaryButton(
          label: AppStrings.delete,
          destructive: true,
          isLoading: deleting,
          onPressed: onDelete,
        ),
        if (onEdit == null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.cannotModifyPurchaseMessage,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  Widget _row(BuildContext context, String label, Widget value) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        value,
      ],
    );
  }
}

class _PurchaseItemCard extends StatelessWidget {
  const _PurchaseItemCard({required this.item});

  final PurchaseItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lineTotal =
        NumberUtils.roundMoney(item.qty * item.purchasePrice);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            item.productName ?? item.productId,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${NumberUtils.roundQty(item.qty)} × '
            '${CurrencyFormatter.format(item.purchasePrice)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${AppStrings.sellingPrice}: '
            '${CurrencyFormatter.format(item.sellingPrice)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: AmountText(
              amount: lineTotal,
              emphasize: true,
              colorBySign: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchaseBatchCard extends StatelessWidget {
  const _PurchaseBatchCard({
    required this.batch,
    required this.productName,
  });

  final Batch batch;
  final String productName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(productName, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${AppStrings.qtyPurchasedLabel}: '
            '${NumberUtils.roundQty(batch.qtyPurchased)} · '
            '${AppStrings.remaining}: '
            '${NumberUtils.roundQty(batch.qtyRemaining)}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${AppStrings.purchasePrice}: '
            '${CurrencyFormatter.format(batch.purchasePrice)} · '
            '${AppStrings.sellingPrice}: '
            '${CurrencyFormatter.format(batch.sellingPrice)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
