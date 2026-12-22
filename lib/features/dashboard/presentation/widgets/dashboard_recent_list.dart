import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/payment_mode_chip.dart';
import '../../domain/models/dashboard_recent_transaction.dart';

/// "Recent transactions" card: rows with the party's initial avatar,
/// reference · date, amount and payment-mode tag.
class DashboardRecentList extends StatelessWidget {
  const DashboardRecentList({
    super.key,
    required this.transactions,
  });

  final List<DashboardRecentTransaction> transactions;

  void _openDetail(BuildContext context, DashboardRecentTransaction tx) {
    switch (tx.type) {
      case 'sale':
        context.push('/sales/${tx.id}');
      case 'purchase':
        context.push('/purchases/${tx.id}');
      default:
        // Party payments have no detail screen yet — open credit book.
        context.go('/more/books?tab=credit');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: AppStrings.recentTransactions,
      children: [
        if (transactions.isEmpty)
          const EmptyState(message: AppStrings.noData, emoji: '🧾')
        else
          for (final tx in transactions)
            ListRow(
              avatarName: _party(tx),
              title: _party(tx),
              subtitle: [
                if (tx.reference.isNotEmpty) tx.reference,
                DateFormatter.formatShort(tx.date),
              ].join(' · '),
              trailingText: CurrencyFormatter.format(tx.amount),
              trailingTag: tx.paymentMode == null
                  ? null
                  : PaymentModeChip(mode: tx.paymentMode!),
              onTap: () => _openDetail(context, tx),
            ),
      ],
    );
  }

  String _party(DashboardRecentTransaction tx) =>
      tx.partyName?.trim().isNotEmpty == true ? tx.partyName! : AppStrings.walkIn;
}
