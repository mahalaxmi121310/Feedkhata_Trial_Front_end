import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/paged_list_view.dart';
import '../../../core/widgets/pill_chip.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/search_field.dart';
import 'supplier_providers.dart';
import 'widgets/supplier_list_tile.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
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
      ref.read(suppliersListProvider.notifier).setSearch(value.trim());
    });
  }

  void _openNew() => context.push('/more/suppliers/new');

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(suppliersListProvider);
    final notifier = ref.read(suppliersListProvider.notifier);
    final hasFilters = state.search.isNotEmpty ||
        state.payableOnly ||
        _searchController.text.isNotEmpty;

    return Scaffold(
      appBar: GradientAppBar(
        title: const Text(AppStrings.suppliers),
        actions: [
          GradientAppBar.addAction(
            tooltip: AppStrings.addSupplier,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SearchField(
                  controller: _searchController,
                  hintText: AppStrings.searchHint,
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: AppSpacing.sm),
                PillChipRow(
                  children: [
                    PillChip(
                      label: AppStrings.all,
                      selected: !state.payableOnly,
                      onTap: () => notifier.setPayableOnly(false),
                    ),
                    PillChip(
                      label: AppStrings.payableOnly,
                      selected: state.payableOnly,
                      onTap: () => notifier.setPayableOnly(true),
                    ),
                  ],
                ),
              ],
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
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.5,
                          child: EmptyState(
                            message: hasFilters
                                ? AppStrings.noSuppliersFiltered
                                : AppStrings.noSuppliers,
                            emoji: '🚚',
                            action: hasFilters
                                ? null
                                : PrimaryButton(
                                    label: AppStrings.addSupplier,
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
                    emptyMessage: AppStrings.noSuppliers,
                    emptyEmoji: '🚚',
                    grouped: true,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.xxl,
                    ),
                    itemBuilder: (context, supplier, _) {
                      return SupplierListTile(
                        supplier: supplier,
                        onTap: () => context.push(
                          '/more/suppliers/${supplier.id}',
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
