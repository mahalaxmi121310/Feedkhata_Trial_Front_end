import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';
import 'list_row.dart';
import 'status_badge.dart';

/// Shared list row for customers / suppliers (prototype people tile:
/// initial avatar, village · phone, balance with a Due/Paid tag).
class PartyListTile extends StatelessWidget {
  const PartyListTile({
    super.key,
    required this.name,
    required this.amountLabel,
    required this.amount,
    required this.onTap,
    this.village,
    this.phone,
    this.emphasizePositiveAmount = true,
  });

  final String name;
  final String? village;
  final String? phone;

  /// Tag text when there is an outstanding balance (e.g. "Due", "Payable").
  final String amountLabel;
  final double amount;
  final bool emphasizePositiveAmount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasBalance = amount > 0;
    final subtitle = [
      if (village != null && village!.isNotEmpty) village!,
      if (phone != null && phone!.isNotEmpty) phone!,
    ].join(' · ');

    return ListRow(
      title: name,
      subtitle: subtitle,
      avatarName: name,
      trailingText: CurrencyFormatter.format(amount),
      trailingColor:
          emphasizePositiveAmount && hasBalance ? AppColors.error : null,
      trailingTag: hasBalance
          ? StatusBadge(kind: StatusBadgeKind.due, label: amountLabel)
          : const StatusBadge(
              kind: StatusBadgeKind.paid,
              label: AppStrings.settled,
            ),
      onTap: onTap,
    );
  }
}
