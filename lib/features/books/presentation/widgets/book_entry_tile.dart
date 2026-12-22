import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/list_row.dart';
import '../../domain/models/book_entry.dart';

/// Book row (prototype: emoji avatar, source + party, signed amount).
class BookEntryTile extends StatelessWidget {
  const BookEntryTile({
    super.key,
    required this.entry,
  });

  final BookEntry entry;

  String get _sourceLabel => switch (entry.type) {
        'sale' => AppStrings.bookSourceSale,
        'purchase' => AppStrings.bookSourcePurchase,
        'payment' => AppStrings.bookSourcePayment,
        _ => entry.type,
      };

  String get _sourceEmoji => switch (entry.type) {
        'sale' => '🧾',
        'purchase' => '🚚',
        'payment' => '💵',
        _ => '📒',
      };

  @override
  Widget build(BuildContext context) {
    final isIn = entry.amountIn > 0;
    final amount = isIn ? entry.amountIn : entry.amountOut;
    final party = (entry.partyName == null || entry.partyName!.isEmpty)
        ? AppStrings.walkInParty
        : entry.partyName!;
    final subtitle = [
      party,
      if (entry.reference.isNotEmpty) entry.reference,
    ].join(' · ');

    return ListRow(
      title: _sourceLabel,
      subtitle: subtitle,
      avatarEmoji: _sourceEmoji,
      trailingText:
          '${isIn ? '+' : '−'}${CurrencyFormatter.format(amount)}',
      trailingColor: isIn ? AppColors.success : AppColors.error,
    );
  }
}
