import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/primary_button.dart';
import 'sale_providers.dart';
import 'widgets/sale_list_tile.dart';
import 'widgets/sales_filters_bar.dart';
import 'widgets/sales_summary_strip.dart';

class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  void _openNew(BuildContext context) => context.push('/sales/new');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(salesListProvider);
    final notifier = ref.read(salesListProvider.notifier);
    final showSummary = state.filterTotalAmount != null && !state.isLoading;

    return Scaffold(
      appBar: GradientAppBar(
        title: const Text(AppStrings.sales),
        actions: [
          GradientAppBar.addAction(
            tooltip: AppStrings.newSale,
            onPressed: () => _openNew(context),
          ),
        ],
      ),
      body: Column(
        children: [
          const SalesFiltersBar(),
          if (showSummary)
            SalesSummaryStrip(
              count: state.totalCount,
              filterTotalAmount: state.filterTotalAmount!,
            ),
          Expanded(
            child: !state.isLoading &&
                    state.items.isEmpty &&
                    state.errorMessage == null
                ? RefreshIndicator(
                    onRefresh: notifier.refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.45,
                          child: EmptyState(
                            message: state.hasActiveFilters
                                ? AppStrings.noSalesFiltered
                                : AppStrings.noSales,
                            emoji: '🧾',
                            action: state.hasActiveFilters
                                ? null
                                : PrimaryButton(
                                    label: AppStrings.newSale,
                                    onPressed: () => _openNew(context),
                                    expanded: false,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  )
                : PagedListView(
                    items: state.items,
                    isLoading: state.isLoading,
                    isLoadingMore: state.isLoadingMore,
                    hasMore: state.hasMore,
                    errorMessage: state.errorMessage,
                    onRetry: notifier.refresh,
                    onRefresh: notifier.refresh,
                    onLoadMore: notifier.loadMore,
                    emptyMessage: AppStrings.noSales,
                    emptyEmoji: '🧾',
                    grouped: true,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.xxl,
                    ),
                    itemBuilder: (context, sale, _) {
                      return SaleListTile(
                        sale: sale,
                        onTap: () => context.push('/sales/${sale.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
