import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/domain/ledger_entry.dart';
import '../../../core/errors/app_exception.dart';
import '../../sales/domain/models/sale.dart';
import '../data/api_customer_repository.dart';
import '../domain/customer_repository.dart';
import '../domain/models/customer.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return ApiCustomerRepository(ref.watch(dioProvider));
});

class CustomersListState {
  const CustomersListState({
    this.items = const [],
    this.search = '',
    this.duesOnly = false,
    this.page = 0,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<Customer> items;
  final String search;
  final bool duesOnly;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  CustomersListState copyWith({
    List<Customer>? items,
    String? search,
    bool? duesOnly,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    Object? errorMessage = _unset,
  }) {
    return CustomersListState(
      items: items ?? this.items,
      search: search ?? this.search,
      duesOnly: duesOnly ?? this.duesOnly,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  static const Object _unset = Object();
}

class CustomersListNotifier extends Notifier<CustomersListState> {
  static const _pageSize = 20;
  int _requestId = 0;

  @override
  CustomersListState build() {
    Future.microtask(loadInitial);
    return const CustomersListState(isLoading: true);
  }

  CustomerRepository get _repo => ref.read(customerRepositoryProvider);

  Future<void> loadInitial() => _load(page: 1, replace: true);

  Future<void> refresh() => _load(page: 1, replace: true);

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.isLoading) return;
    await _load(page: state.page + 1, replace: false);
  }

  void setSearch(String search) {
    if (state.search == search) return;
    state = state.copyWith(search: search);
    _load(page: 1, replace: true);
  }

  void setDuesOnly(bool duesOnly) {
    if (state.duesOnly == duesOnly) return;
    state = state.copyWith(duesOnly: duesOnly);
    _load(page: 1, replace: true);
  }

  Future<void> _load({required int page, required bool replace}) async {
    final requestId = ++_requestId;
    state = state.copyWith(
      isLoading: replace,
      isLoadingMore: !replace,
      errorMessage: null,
    );

    try {
      final result = await _repo.list(
        search: state.search.isEmpty ? null : state.search,
        hasDue: state.duesOnly ? true : null,
        page: page,
        limit: _pageSize,
      );
      if (requestId != _requestId) return;

      state = state.copyWith(
        items: replace ? result.items : [...state.items, ...result.items],
        page: result.page,
        hasMore: result.hasMore,
        isLoading: false,
        isLoadingMore: false,
        errorMessage: null,
      );
    } on AppException catch (e) {
      if (requestId != _requestId) return;
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        errorMessage: e.userMessage,
      );
    } catch (_) {
      if (requestId != _requestId) return;
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        errorMessage: AppStrings.somethingWentWrong,
      );
    }
  }
}

final customersListProvider =
    NotifierProvider.autoDispose<CustomersListNotifier, CustomersListState>(
  CustomersListNotifier.new,
);

final customerDetailProvider =
    FutureProvider.autoDispose.family<Customer, String>((ref, customerId) {
  return ref.watch(customerRepositoryProvider).getById(customerId);
});

final customerLedgerProvider =
    FutureProvider.autoDispose.family<List<LedgerEntry>, String>(
  (ref, customerId) {
    return ref.watch(customerRepositoryProvider).ledger(customerId);
  },
);

final customerSalesProvider =
    FutureProvider.autoDispose.family<List<Sale>, String>((ref, customerId) {
  return ref.watch(customerRepositoryProvider).sales(customerId);
});
