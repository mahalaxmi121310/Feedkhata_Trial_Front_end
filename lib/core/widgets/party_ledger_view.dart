import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_strings.dart';
import '../domain/ledger_entry.dart';
import '../errors/app_exception.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import 'empty_state.dart';
import 'error_state.dart';
import 'list_row.dart';
import 'loading_view.dart';

/// Shared ledger list for customers / suppliers (prototype ledger tiles:
/// reference, date · Debit/Credit, signed amount, running balance).
class PartyLedgerView extends StatelessWidget {
  const PartyLedgerView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.onRefresh,
  });

  final AsyncValue<List<LedgerEntry>> value;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const LoadingView(),
      error: (error, _) => ErrorState(
        message: error is AppException
            ? error.userMessage
            : AppStrings.somethingWentWrong,
        onRetry: onRetry,
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height *
                      AppSizes.emptyListFraction,
                  child: const EmptyState(
                    message: AppStrings.noLedgerEntries,
                    emoji: '📒',
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: entries.length,
            itemBuilder: (context, index) => GroupedRow(
              isFirst: index == 0,
              isLast: index == entries.length - 1,
              child: _LedgerRow(entry: entries[index]),
            ),
          ),
        );
      },
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({required this.entry});

  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final isDebit = entry.debit > 0;
    final amount = isDebit ? entry.debit : entry.credit;
    final title = entry.reference.isEmpty ? entry.type : entry.reference;
    final note = entry.note?.trim();
    final showNote =
        note != null && note.isNotEmpty && note != entry.reference.trim();
    final subtitle = [
      DateFormatter.formatShort(entry.date),
      isDebit ? AppStrings.debit : AppStrings.creditLabel,
      if (showNote) note,
    ].join(' · ');

    return ListRow(
      title: title,
      subtitle: subtitle,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            CurrencyFormatter.format(amount),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: isDebit ? AppColors.error : AppColors.success,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${AppStrings.balShort} '
            '${CurrencyFormatter.format(entry.runningBalance)}',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
