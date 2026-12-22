import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../domain/models/book_summary.dart';

/// Books hero (prototype `book()`): current balance plus the period's
/// opening, money in and money out.
class BookSummaryHeader extends StatelessWidget {
  const BookSummaryHeader({
    super.key,
    required this.summary,
  });

  final BookSummary summary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: HeroCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HeroLabel(AppStrings.currentBalance),
            HeroValue(amount: summary.closing),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Cell(
                    label: AppStrings.openingBalance,
                    value: CurrencyFormatter.format(summary.opening),
                  ),
                ),
                Expanded(
                  child: _Cell(
                    label: AppStrings.totalIn,
                    value: '+${CurrencyFormatter.format(summary.totalIn)}',
                  ),
                ),
                Expanded(
                  child: _Cell(
                    label: AppStrings.totalOut,
                    value: '−${CurrencyFormatter.format(summary.totalOut)}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroLabel(label, maxLines: 1),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
