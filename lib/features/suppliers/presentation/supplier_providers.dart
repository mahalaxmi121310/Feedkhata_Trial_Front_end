import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/domain/ledger_entry.dart';
import '../../../core/errors/app_exception.dart';
import '../../purchases/domain/models/purchase.dart';
import '../data/api_supplier_repository.dart';
import '../domain/models/supplier.dart';
import '../domain/supplier_repository.dart';

final supplierRepositoryProvider = Provider<SupplierRepository>((ref) {
  return ApiSupplierRepository(ref.watch(dioProvider));
});

class SuppliersListState {
  const SuppliersListState({
    this.items = const [],
    this.search = '',
    this.payableOnly = false,
    this.page = 0,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<Supplier> items;
  final String search;
  final bool payableOnly;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  SuppliersListState copyWith({
    List<Supplier>? items,
    String? search,
    bool? payableOnly,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    Object? errorMessage = _unset,
  }) {
    return SuppliersListState(
      items: items ?? this.items,
      search: search ?? this.search,
      payableOnly: payableOnly ?? this.payableOnly,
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

class SuppliersListNotifier extends Notifier<SuppliersListState> {
  static const _pageSize = 20;
  int _requestId = 0;

  @override
  SuppliersListState build() {
    Future.microtask(loadInitial);
    return const SuppliersListState(isLoading: true);
  }

  SupplierRepository get _repo => ref.read(supplierRepositoryProvider);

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

  void setPayableOnly(bool payableOnly) {
    if (state.payableOnly == payableOnly) return;
    state = state.copyWith(payableOnly: payableOnly);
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
        hasDue: state.payableOnly ? true : null,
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

final suppliersListProvider =
    NotifierProvider.autoDispose<SuppliersListNotifier, SuppliersListState>(
  SuppliersListNotifier.new,
);

final supplierDetailProvider =
    FutureProvider.autoDispose.family<Supplier, String>((ref, supplierId) {
  return ref.watch(supplierRepositoryProvider).getById(supplierId);
});

final supplierLedgerProvider =
    FutureProvider.autoDispose.family<List<LedgerEntry>, String>(
  (ref, supplierId) {
    return ref.watch(supplierRepositoryProvider).ledger(supplierId);
  },
);

final supplierPurchasesProvider =
    FutureProvider.autoDispose.family<List<Purchase>, String>(
  (ref, supplierId) {
    return ref.watch(supplierRepositoryProvider).purchases(supplierId);
  },
);
