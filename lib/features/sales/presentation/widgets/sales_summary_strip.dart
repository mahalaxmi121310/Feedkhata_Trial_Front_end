import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/hero_card.dart';

/// Shows filter count + total when [filterTotalAmount] is provided by meta.
class SalesSummaryStrip extends StatelessWidget {
  const SalesSummaryStrip({
    super.key,
    required this.count,
    required this.filterTotalAmount,
  });

  final int count;
  final double filterTotalAmount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: HeroCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(child: HeroLabel(AppStrings.salesFilterCount(count))),
            const SizedBox(width: 12),
            Flexible(child: HeroValue(amount: filterTotalAmount, fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
