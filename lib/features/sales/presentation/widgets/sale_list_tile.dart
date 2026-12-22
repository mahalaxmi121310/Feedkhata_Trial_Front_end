import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/models/sale.dart';

/// Sales list row (prototype: customer, invoice · date, amount, Due/Paid).
class SaleListTile extends StatelessWidget {
  const SaleListTile({
    super.key,
    required this.sale,
    required this.onTap,
  });

  final Sale sale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dueAmount = NumberUtils.roundMoney(sale.dueAmount);
    final due = dueAmount > 0 && !sale.isVoided;
    final customer = sale.customerName?.isNotEmpty == true
        ? sale.customerName!
        : AppStrings.walkIn;
    final date = sale.saleDate != null
        ? DateFormatter.formatShort(sale.saleDate!)
        : AppStrings.emDash;

    return ListRow(
      title: customer,
      subtitle: '${sale.invoiceNo} · $date',
      avatarName: customer,
      trailingText: CurrencyFormatter.format(sale.totalAmount),
      trailingTag: sale.isVoided
          ? const StatusBadge(kind: StatusBadgeKind.voided)
          : due
              ? StatusBadge(
                  kind: StatusBadgeKind.due,
                  label: AppStrings.dueTag(CurrencyFormatter.format(dueAmount)),
                )
              : const StatusBadge(kind: StatusBadgeKind.paid),
      onTap: onTap,
    );
  }
}
