import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/models/purchase.dart';

/// Purchases list row (prototype: supplier, invoice · date, amount,
/// Payable/Paid tag).
class PurchaseListTile extends StatelessWidget {
  const PurchaseListTile({
    super.key,
    required this.purchase,
    required this.onTap,
  });

  final Purchase purchase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dueAmount = NumberUtils.roundMoney(purchase.dueAmount);
    final invoice = purchase.invoiceNo?.isNotEmpty == true
        ? purchase.invoiceNo!
        : purchase.id;
    final supplier = purchase.supplierName?.isNotEmpty == true
        ? purchase.supplierName!
        : AppStrings.emDash;
    final date = purchase.purchaseDate != null
        ? DateFormatter.formatShort(purchase.purchaseDate!)
        : AppStrings.emDash;

    return ListRow(
      title: supplier,
      subtitle: '$invoice · $date',
      avatarName: purchase.supplierName?.isNotEmpty == true ? supplier : null,
      avatarEmoji: purchase.supplierName?.isNotEmpty == true ? null : '🚚',
      trailingText: CurrencyFormatter.format(purchase.totalAmount),
      trailingTag: dueAmount > 0
          ? StatusBadge(
              kind: StatusBadgeKind.due,
              label:
                  AppStrings.payableTag(CurrencyFormatter.format(dueAmount)),
            )
          : const StatusBadge(kind: StatusBadgeKind.paid),
      onTap: onTap,
    );
  }
}
