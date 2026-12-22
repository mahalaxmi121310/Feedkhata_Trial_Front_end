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
import 'customer_providers.dart';
import 'widgets/customer_list_tile.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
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
      ref.read(customersListProvider.notifier).setSearch(value.trim());
    });
  }

  void _openNew() => context.push('/more/customers/new');

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customersListProvider);
    final notifier = ref.read(customersListProvider.notifier);
    final hasFilters =
        state.search.isNotEmpty || state.duesOnly || _searchController.text.isNotEmpty;

    return Scaffold(
      appBar: GradientAppBar(
        title: const Text(AppStrings.customers),
        actions: [
          GradientAppBar.addAction(
            tooltip: AppStrings.addCustomer,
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
                      selected: !state.duesOnly,
                      onTap: () => notifier.setDuesOnly(false),
                    ),
                    PillChip(
                      label: AppStrings.duesOnly,
                      selected: state.duesOnly,
                      onTap: () => notifier.setDuesOnly(true),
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
                                ? AppStrings.noCustomersFiltered
                                : AppStrings.noCustomers,
                            emoji: '👥',
                            action: hasFilters
                                ? null
                                : PrimaryButton(
                                    label: AppStrings.addCustomer,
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
                    emptyMessage: AppStrings.noCustomers,
                    emptyEmoji: '👥',
                    grouped: true,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.xxl,
                    ),
                    itemBuilder: (context, customer, _) {
                      return CustomerListTile(
                        customer: customer,
                        onTap: () => context.push(
                          '/more/customers/${customer.id}',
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
