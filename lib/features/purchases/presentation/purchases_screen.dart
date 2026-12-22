import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/primary_button.dart';
import 'purchase_providers.dart';
import 'widgets/purchase_list_tile.dart';
import 'widgets/purchases_filters_bar.dart';
import 'widgets/purchases_summary_strip.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class PurchasesScreen extends ConsumerWidget {
  const PurchasesScreen({super.key});

  void _openNew(BuildContext context) => context.push('/purchases/new');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(purchasesListProvider);
    final notifier = ref.read(purchasesListProvider.notifier);
    final showSummary = state.filterTotalAmount != null && !state.isLoading;

    return Scaffold(
      appBar: GradientAppBar(
        title: const Text(AppStrings.purchases),
        actions: [
          GradientAppBar.addAction(
            tooltip: AppStrings.newPurchase,
            onPressed: () => _openNew(context),
          ),
        ],
      ),
      body: Column(
        children: [
          const PurchasesFiltersBar(),
          if (showSummary)
            PurchasesSummaryStrip(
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
                                ? AppStrings.noPurchasesFiltered
                                : AppStrings.noPurchases,
                            emoji: '🛒',
                            action: state.hasActiveFilters
                                ? null
                                : PrimaryButton(
                                    label: AppStrings.newPurchase,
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
                    emptyMessage: AppStrings.noPurchases,
                    emptyEmoji: '🛒',
                    grouped: true,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.xxl,
                    ),
                    itemBuilder: (context, purchase, _) {
                      return PurchaseListTile(
                        purchase: purchase,
                        onTap: () =>
                            context.push('/purchases/${purchase.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
