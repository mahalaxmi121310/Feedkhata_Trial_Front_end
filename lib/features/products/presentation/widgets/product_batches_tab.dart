import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/product_unit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../../domain/models/batch.dart';
import '../../domain/models/product.dart';
import '../product_providers.dart';
import 'product_qty_label.dart';
import 'stock_adjustment_sheet.dart';

class ProductBatchesTab extends ConsumerStatefulWidget {
  const ProductBatchesTab({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<ProductBatchesTab> createState() => _ProductBatchesTabState();
}

class _ProductBatchesTabState extends ConsumerState<ProductBatchesTab> {
  bool _activeOnly = true;

  Future<void> _adjust(Batch batch) async {
    final ok = await StockAdjustmentSheet.show(
      context,
      ref: ref,
      product: widget.product,
      batch: batch,
    );
    if (ok != true || !mounted) return;
    invalidateAfterStockAdjustment(ref, productId: widget.product.id);
  }

  @override
  Widget build(BuildContext context) {
    final params = ProductBatchesParams(
      productId: widget.product.id,
      activeOnly: _activeOnly,
    );
    final async = ref.watch(productBatchesProvider(params));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            0,
          ),
          child: PillChipRow(
            children: [
              PillChip(
                label: AppStrings.activeOnly,
                selected: _activeOnly,
                onTap: () => setState(() => _activeOnly = true),
              ),
              PillChip(
                label: AppStrings.all,
                selected: !_activeOnly,
                onTap: () => setState(() => _activeOnly = false),
              ),
            ],
          ),
        ),
        Expanded(
          child: async.when(
            loading: () => const LoadingView(),
            error: (error, _) => ErrorState(
              message: error is AppException
                  ? error.userMessage
                  : AppStrings.somethingWentWrong,
              onRetry: () => ref.invalidate(productBatchesProvider(params)),
            ),
            data: (batches) {
              Future<void> refresh() async {
                ref.invalidate(productBatchesProvider(params));
                await ref.read(productBatchesProvider(params).future);
              }

              if (batches.isEmpty) {
                return RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.sizeOf(context).height *
                            AppSizes.emptyListFraction,
                        child: const EmptyState(
                          message: AppStrings.noBatches,
                          emoji: '📦',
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
                  itemCount: batches.length,
                  itemBuilder: (context, index) {
                    return _BatchCard(
                      batch: batches[index],
                      unit: widget.product.unit,
                      onAdjust: () => _adjust(batches[index]),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BatchCard extends StatelessWidget {
  const _BatchCard({
    required this.batch,
    required this.unit,
    required this.onAdjust,
  });

  final Batch batch;
  final ProductUnit unit;
  final VoidCallback onAdjust;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final purchased = NumberUtils.roundQty(batch.qtyPurchased);
    final remaining = NumberUtils.roundQty(batch.qtyRemaining);
    final progress = purchased <= 0
        ? 0.0
        : (remaining / purchased).clamp(0.0, 1.0);
    final margin = NumberUtils.roundMoney(
      batch.sellingPrice - batch.purchasePrice,
    );

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      batch.supplierName?.isNotEmpty == true
                          ? batch.supplierName!
                          : AppStrings.emDash,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      DateFormatter.format(batch.purchaseDate),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onAdjust,
                child: const Text(AppStrings.adjustStock),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${AppStrings.purchasePrice}: '
                  '${CurrencyFormatter.format(batch.purchasePrice)}',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              AmountText(
                amount: batch.sellingPrice,
                colorBySign: false,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.remainingOfPurchased(
              formatProductQty(remaining, unit),
              formatProductQty(purchased, unit),
            ),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: AppColors.primaryLight,
              backgroundColor: AppColors.dividerOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${AppStrings.marginPerUnit}: '
            '${CurrencyFormatter.format(margin)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
