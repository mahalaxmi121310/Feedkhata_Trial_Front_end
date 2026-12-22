import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../book_providers.dart';

class BooksDateFiltersBar extends ConsumerWidget {
  const BooksDateFiltersBar({
    super.key,
    required this.kind,
  });

  final BookLedgerKind kind;

  Future<void> _pickCustomRange(
    BuildContext context,
    WidgetRef ref,
    BookLedgerState state,
  ) async {
    final now = DateTime.now();
    final initial = DateTimeRange(
      start: state.from ?? DateTime(now.year, now.month, 1),
      end: state.to ?? now,
    );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: initial,
    );
    if (picked == null) return;
    ref
        .read(bookLedgerProvider(kind).notifier)
        .setCustomDateRange(picked.start, picked.end);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookLedgerProvider(kind));
    final notifier = ref.read(bookLedgerProvider(kind).notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: PillChipRow(
        children: [
          for (final preset in [
            BooksDatePreset.today,
            BooksDatePreset.last7Days,
            BooksDatePreset.thisMonth,
            BooksDatePreset.custom,
          ])
            PillChip(
              label: _dateLabel(preset, state),
              leading: preset == BooksDatePreset.custom ? '📅' : null,
              selected: state.datePreset == preset,
              onTap: () {
                if (preset == BooksDatePreset.custom) {
                  _pickCustomRange(context, ref, state);
                } else {
                  notifier.setDatePreset(preset);
                }
              },
            ),
        ],
      ),
    );
  }

  String _dateLabel(BooksDatePreset preset, BookLedgerState state) {
    switch (preset) {
      case BooksDatePreset.today:
        return AppStrings.dateToday;
      case BooksDatePreset.last7Days:
        return AppStrings.dateLast7Days;
      case BooksDatePreset.thisMonth:
        return AppStrings.dateThisMonth;
      case BooksDatePreset.custom:
        if (state.datePreset == BooksDatePreset.custom &&
            state.from != null &&
            state.to != null) {
          return '${DateFormatter.format(state.from!)} – '
              '${DateFormatter.format(state.to!)}';
        }
        return AppStrings.dateCustom;
    }
  }
}
