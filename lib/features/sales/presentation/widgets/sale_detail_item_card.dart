import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/models/sale_item.dart';
import 'sale_allocation_text.dart';

class SaleDetailItemCard extends StatelessWidget {
  const SaleDetailItemCard({super.key, required this.item});

  final SaleItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.productName ?? item.productId,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              AmountText(amount: item.lineTotal, colorBySign: false),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${AppStrings.qty}: ${NumberUtils.roundQty(item.qty)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (item.allocations.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            SaleAllocationText(allocations: item.allocations),
          ],
        ],
      ),
    );
  }
}
