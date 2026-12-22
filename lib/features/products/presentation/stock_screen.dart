import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/search_field.dart';
import 'product_providers.dart';
import 'widgets/product_list_tile.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(AppDurations.searchDebounce, () {
      ref.read(productsListProvider.notifier).setSearch(value.trim());
    });
  }

  void _openNew() => context.push('/stock/new');

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productsListProvider);
    final notifier = ref.read(productsListProvider.notifier);
    final hasSearch =
        state.search.isNotEmpty || _searchController.text.isNotEmpty;

    return Scaffold(
      appBar: GradientAppBar(
        title: const Text(AppStrings.stock),
        actions: [
          GradientAppBar.addAction(
            tooltip: AppStrings.addProduct,
            onPressed: _openNew,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: SearchField(
              controller: _searchController,
              hintText: AppStrings.searchHint,
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: !state.isLoading &&
                    state.items.isEmpty &&
                    state.errorMessage == null
                ? RefreshIndicator(
                    onRefresh: notifier.refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.5,
                          child: EmptyState(
                            message: hasSearch
                                ? AppStrings.noProductsFiltered
                                : AppStrings.noProducts,
                            emoji: '📦',
                            action: hasSearch
                                ? null
                                : PrimaryButton(
                                    label: AppStrings.addProduct,
                                    onPressed: _openNew,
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
                    emptyMessage: AppStrings.noProducts,
                    emptyEmoji: '📦',
                    grouped: true,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.xxl,
                    ),
                    itemBuilder: (context, product, _) {
                      return ProductListTile(
                        product: product,
                        onTap: () => context.push('/stock/${product.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
