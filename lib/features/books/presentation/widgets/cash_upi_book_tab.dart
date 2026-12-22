import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/models/book_entry.dart';
import '../../domain/models/book_summary.dart';
import '../book_providers.dart';
import 'book_entry_tile.dart';
import 'book_summary_header.dart';
import 'books_date_filters_bar.dart';

class CashUpiBookTab extends ConsumerWidget {
  const CashUpiBookTab({
    super.key,
    required this.kind,
  });

  final BookLedgerKind kind;

  Map<DateTime, List<BookEntry>> _groupByDay(List<BookEntry> entries) {
    final map = <DateTime, List<BookEntry>>{};
    for (final entry in entries) {
      final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
      map.putIfAbsent(day, () => []).add(entry);
    }
    final keys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (final k in keys) k: map[k]!};
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookLedgerProvider(kind));
    final notifier = ref.read(bookLedgerProvider(kind).notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BooksDateFiltersBar(kind: kind),
        Expanded(child: _buildBody(context, state, notifier)),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    BookLedgerState state,
    BookLedgerNotifier notifier,
  ) {
    if (state.isLoading && state.summary == null) {
      return const LoadingView();
    }

    if (state.errorMessage != null && state.summary == null) {
      return ErrorState(
        message: state.errorMessage!,
        onRetry: notifier.refresh,
      );
    }

    final summary = state.summary;
    if (summary == null) {
      return ErrorState(
        message: AppStrings.somethingWentWrong,
        onRetry: notifier.refresh,
      );
    }

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: _BookLedgerScroll(
        summary: summary,
        grouped: _groupByDay(summary.entries),
        isLoading: state.isLoading,
      ),
    );
  }
}

class _BookLedgerScroll extends StatelessWidget {
  const _BookLedgerScroll({
    required this.summary,
    required this.grouped,
    required this.isLoading,
  });

  final BookSummary summary;
  final Map<DateTime, List<BookEntry>> grouped;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final days = grouped.keys.toList();

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              BookSummaryHeader(summary: summary),
              const SizedBox(height: AppSpacing.md),
              if (isLoading)
                const LinearProgressIndicator(minHeight: AppSizes.hairline)
              else
                const SizedBox(height: 2),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
        if (days.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              message: AppStrings.noBookEntries,
              emoji: '📒',
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final day = days[index];
                final entries = grouped[day]!;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    12,
                  ),
                  child: SectionCard(
                    title: DateFormatter.format(day),
                    children: [
                      for (final entry in entries) BookEntryTile(entry: entry),
                    ],
                  ),
                );
              },
              childCount: days.length,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
      ],
    );
  }
}
