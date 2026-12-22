import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/product_unit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/models/stock_history_entry.dart';
import '../product_providers.dart';
import 'product_qty_label.dart';

class ProductHistoryTab extends ConsumerWidget {
  const ProductHistoryTab({
    super.key,
    required this.productId,
    required this.unit,
  });

  final String productId;
  final ProductUnit unit;

  String _typeLabel(String type) {
    return switch (type) {
      'purchase' => AppStrings.historyPurchase,
      'sale' => AppStrings.historySale,
      'adjustment' => AppStrings.historyAdjustment,
      _ => type,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(productStockHistoryProvider(productId));

    return async.when(
      loading: () => const LoadingView(),
      error: (error, _) => ErrorState(
        message: error is AppException
            ? error.userMessage
            : AppStrings.somethingWentWrong,
        onRetry: () => ref.invalidate(productStockHistoryProvider(productId)),
      ),
      data: (entries) {
        Future<void> refresh() async {
          ref.invalidate(productStockHistoryProvider(productId));
          await ref.read(productStockHistoryProvider(productId).future);
        }

        if (entries.isEmpty) {
          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height *
                      AppSizes.emptyListFraction,
                  child: const EmptyState(
                    message: AppStrings.noStockHistory,
                    icon: Icons.history,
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
            itemCount: entries.length,
            itemBuilder: (context, index) {
              return _HistoryTile(
                entry: entries[index],
                unit: unit,
                typeLabel: _typeLabel(entries[index].type),
              );
            },
          ),
        );
      },
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.entry,
    required this.unit,
    required this.typeLabel,
  });

  final StockHistoryEntry entry;
  final ProductUnit unit;
  final String typeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qty = NumberUtils.roundQty(entry.qtyChange);
    final isOut = qty < 0;
    final color = isOut ? AppColors.error : AppColors.success;
    final qtyText = formatProductQty(qty.abs(), unit);
    final signed = isOut ? '−$qtyText' : '+$qtyText';

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(typeLabel, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  DateFormatter.format(entry.date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (entry.reference != null && entry.reference!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    entry.reference!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (entry.reason != null && entry.reason!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(entry.reason!, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
          Text(
            signed,
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
