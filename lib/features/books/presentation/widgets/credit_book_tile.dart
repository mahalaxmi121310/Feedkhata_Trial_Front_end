import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/models/credit_book_item.dart';

/// Credit book row: party avatar, kind · village, amount with a tag, and a
/// quick receive / pay action.
class CreditBookTile extends StatelessWidget {
  const CreditBookTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onRecordPayment,
    this.isFirst = false,
    this.isLast = false,
  });

  final CreditBookItem item;
  final VoidCallback onTap;
  final VoidCallback onRecordPayment;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final isSupplier = item.partyType == 'supplier';
    final subtitle = [
      isSupplier ? AppStrings.supplierDetail : AppStrings.customerDetail,
      if (item.village != null && item.village!.isNotEmpty) item.village!,
      if (item.phone != null && item.phone!.isNotEmpty) item.phone!,
    ].join(' · ');

    return GroupedRow(
      isFirst: isFirst,
      isLast: isLast,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListRow(
            title: item.partyName,
            subtitle: subtitle,
            avatarName: item.partyName,
            trailingText: CurrencyFormatter.format(item.amount),
            trailingColor: AppColors.error,
            trailingTag: StatusBadge(
              kind: StatusBadgeKind.due,
              label: isSupplier ? AppStrings.payableAmount : null,
            ),
            onTap: onTap,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onRecordPayment,
              child: Text(
                isSupplier ? AppStrings.paySupplier : AppStrings.receivePayment,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
