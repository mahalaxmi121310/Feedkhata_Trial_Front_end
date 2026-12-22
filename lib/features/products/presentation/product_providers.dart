import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../reports/presentation/report_providers.dart';
import '../data/api_product_repository.dart';
import '../domain/models/batch.dart';
import '../domain/models/product.dart';
import '../domain/models/stock_history_entry.dart';
import '../domain/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ApiProductRepository(ref.watch(dioProvider));
});

class ProductsListState {
  const ProductsListState({
    this.items = const [],
    this.search = '',
    this.page = 0,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<Product> items;
  final String search;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  ProductsListState copyWith({
    List<Product>? items,
    String? search,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    Object? errorMessage = _unset,
  }) {
    return ProductsListState(
      items: items ?? this.items,
      search: search ?? this.search,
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

class ProductsListNotifier extends Notifier<ProductsListState> {
  static const _pageSize = 20;
  int _requestId = 0;

  @override
  ProductsListState build() {
    Future.microtask(loadInitial);
    return const ProductsListState(isLoading: true);
  }

  ProductRepository get _repo => ref.read(productRepositoryProvider);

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

final productsListProvider =
    NotifierProvider.autoDispose<ProductsListNotifier, ProductsListState>(
  ProductsListNotifier.new,
);

final productDetailProvider =
    FutureProvider.autoDispose.family<Product, String>((ref, productId) {
  return ref.watch(productRepositoryProvider).getById(productId);
});

class ProductBatchesParams {
  const ProductBatchesParams({
    required this.productId,
    this.activeOnly = true,
  });

  final String productId;
  final bool activeOnly;

  @override
  bool operator ==(Object other) =>
      other is ProductBatchesParams &&
      other.productId == productId &&
      other.activeOnly == activeOnly;

  @override
  int get hashCode => Object.hash(productId, activeOnly);
}

final productBatchesProvider = FutureProvider.autoDispose
    .family<List<Batch>, ProductBatchesParams>((ref, params) {
  return ref.watch(productRepositoryProvider).batches(
        productId: params.productId,
        active: params.activeOnly ? true : null,
      );
});

final productStockHistoryProvider =
    FutureProvider.autoDispose.family<List<StockHistoryEntry>, String>(
  (ref, productId) {
    return ref.watch(productRepositoryProvider).stockHistory(productId);
  },
);

/// Invalidates product/stock views and dashboard after a stock adjustment.
void invalidateAfterStockAdjustment(WidgetRef ref, {required String productId}) {
  ref.invalidate(productDetailProvider(productId));
  ref.invalidate(
    productBatchesProvider(
      ProductBatchesParams(productId: productId, activeOnly: true),
    ),
  );
  ref.invalidate(
    productBatchesProvider(
      ProductBatchesParams(productId: productId, activeOnly: false),
    ),
  );
  ref.invalidate(productStockHistoryProvider(productId));
  ref.invalidate(productsListProvider);
  ref.invalidate(dashboardProvider);
  invalidateReportProviders(ref);
}

/// Invalidates list, dashboard, and reports after product create/update/status.
void invalidateAfterProductMutation(WidgetRef ref, {String? productId}) {
  ref.invalidate(productsListProvider);
  ref.invalidate(dashboardProvider);
  if (productId != null && productId.isNotEmpty) {
    ref.invalidate(productDetailProvider(productId));
  }
  invalidateReportProviders(ref);
}
