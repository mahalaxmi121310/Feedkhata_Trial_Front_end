import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/hero_card.dart';

class ReportTotalItem {
  const ReportTotalItem({
    required this.label,
    required this.value,
    this.isCount = false,
  });

  final String label;
  final num value;
  final bool isCount;
}

/// Report hero: the first total is the headline figure, the rest sit in a
/// row underneath (prototype `rep()` hero card).
class ReportTotalsHeader extends StatelessWidget {
  const ReportTotalsHeader({
    super.key,
    required this.items,
  });

  final List<ReportTotalItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final head = items.first;
    final rest = items.skip(1).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: HeroCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeroLabel(head.label),
            if (head.isCount)
              CountUp(
                value: head.value,
                builder: (context, v) =>
                    HeroValue(text: AppStrings.itemsCount(v.round())),
              )
            else
              HeroValue(amount: head.value),
            if (rest.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final item in rest)
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 88),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HeroLabel(item.label, maxLines: 1),
                          Text(
                            item.isCount
                                ? item.value.toInt().toString()
                                : CurrencyFormatter.format(item.value),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
