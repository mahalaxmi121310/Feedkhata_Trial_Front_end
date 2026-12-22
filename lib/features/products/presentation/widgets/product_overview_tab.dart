import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/models/product.dart';
import '../product_providers.dart';
import 'product_qty_label.dart';

class ProductOverviewTab extends ConsumerWidget {
  const ProductOverviewTab({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batchesAsync = ref.watch(
      productBatchesProvider(
        ProductBatchesParams(productId: product.id, activeOnly: false),
      ),
    );

    return batchesAsync.when(
      loading: () => const LoadingView(),
      error: (error, _) => ErrorState(
        message: error is AppException
            ? error.userMessage
            : AppStrings.somethingWentWrong,
        onRetry: () => ref.invalidate(
          productBatchesProvider(
            ProductBatchesParams(productId: product.id, activeOnly: false),
          ),
        ),
      ),
      data: (batches) {
        final stockValue = NumberUtils.roundMoney(
          batches.fold<double>(
            0,
            (sum, b) => sum + b.qtyRemaining * b.purchasePrice,
          ),
        );
        final theme = Theme.of(context);
        final nextPrice = product.nextPrice;
        final nextAfter = product.nextPriceAfterQty;
        final batchesParams = ProductBatchesParams(
          productId: product.id,
          activeOnly: false,
        );

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(productDetailProvider(product.id));
            ref.invalidate(productBatchesProvider(batchesParams));
            await Future.wait([
              ref.read(productDetailProvider(product.id).future),
              ref.read(productBatchesProvider(batchesParams).future),
            ]);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MetricRow(
                      label: AppStrings.totalStock,
                      child: Text(
                        formatProductQty(product.totalStock, product.unit),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Divider(height: AppSpacing.lg),
                    _MetricRow(
                      label: AppStrings.currentPrice,
                      child: product.currentSellingPrice == null
                          ? Text(
                              AppStrings.emDash,
                              style: theme.textTheme.titleMedium,
                            )
                          : AmountText(
                              amount: product.currentSellingPrice!,
                              emphasize: true,
                              colorBySign: false,
                            ),
                    ),
                    if (nextPrice != null && nextAfter != null) ...[
                      const Divider(height: AppSpacing.lg),
                      _MetricRow(
                        label: AppStrings.nextPrice,
                        child: Text(
                          AppStrings.nextPriceAfter(
                            CurrencyFormatter.format(nextPrice),
                            formatProductQty(nextAfter, product.unit),
                          ),
                          style: theme.textTheme.bodyLarge,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                    const Divider(height: AppSpacing.lg),
                    _MetricRow(
                      label: AppStrings.lowStockLimit,
                      child: Text(
                        formatProductQty(product.lowStockLimit, product.unit),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const Divider(height: AppSpacing.lg),
                    _MetricRow(
                      label: AppStrings.stockValue,
                      child: AmountText(
                        amount: stockValue,
                        emphasize: true,
                        colorBySign: false,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(child: child),
      ],
    );
  }
}
