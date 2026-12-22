import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/domain/payment_mode.dart';
import '../../../core/errors/app_exception.dart';
import '../../books/presentation/book_providers.dart';
import '../../customers/presentation/customer_providers.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../products/presentation/product_providers.dart';
import '../../reports/presentation/report_providers.dart';
import '../data/api_sale_repository.dart';
import '../domain/models/sale.dart';
import '../domain/sale_repository.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

final saleRepositoryProvider = Provider<SaleRepository>((ref) {
  return ApiSaleRepository(ref.watch(dioProvider));
});

enum SalesDatePreset { today, last7Days, thisMonth, custom }

class SalesListState {
  const SalesListState({
    this.items = const [],
    this.datePreset = SalesDatePreset.thisMonth,
    this.from,
    this.to,
    this.paymentMode,
    this.customerId,
    this.customerName,
    this.page = 0,
    this.hasMore = false,
    this.totalCount = 0,
    this.filterTotalAmount,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<Sale> items;
  final SalesDatePreset datePreset;
  final DateTime? from;
  final DateTime? to;
  final PaymentMode? paymentMode;
  final String? customerId;
  final String? customerName;
  final int page;
  final bool hasMore;
  final int totalCount;
  final double? filterTotalAmount;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get hasActiveFilters =>
      datePreset != SalesDatePreset.thisMonth ||
      paymentMode != null ||
      (customerId != null && customerId!.isNotEmpty);

  SalesListState copyWith({
    List<Sale>? items,
    SalesDatePreset? datePreset,
    Object? from = _unset,
    Object? to = _unset,
    Object? paymentMode = _unset,
    Object? customerId = _unset,
    Object? customerName = _unset,
    int? page,
    bool? hasMore,
    int? totalCount,
    Object? filterTotalAmount = _unset,
    bool? isLoading,
    bool? isLoadingMore,
    Object? errorMessage = _unset,
  }) {
    return SalesListState(
      items: items ?? this.items,
      datePreset: datePreset ?? this.datePreset,
      from: identical(from, _unset) ? this.from : from as DateTime?,
      to: identical(to, _unset) ? this.to : to as DateTime?,
      paymentMode: identical(paymentMode, _unset)
          ? this.paymentMode
          : paymentMode as PaymentMode?,
      customerId: identical(customerId, _unset)
          ? this.customerId
          : customerId as String?,
      customerName: identical(customerName, _unset)
          ? this.customerName
          : customerName as String?,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      totalCount: totalCount ?? this.totalCount,
      filterTotalAmount: identical(filterTotalAmount, _unset)
          ? this.filterTotalAmount
          : filterTotalAmount as double?,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  static const Object _unset = Object();
}

({DateTime from, DateTime to}) salesDateRangeForPreset(SalesDatePreset preset) {
  final now = _dateOnly(DateTime.now());
  switch (preset) {
    case SalesDatePreset.today:
      return (from: now, to: now);
    case SalesDatePreset.last7Days:
      return (from: now.subtract(const Duration(days: 6)), to: now);
    case SalesDatePreset.thisMonth:
      return (from: DateTime(now.year, now.month, 1), to: now);
    case SalesDatePreset.custom:
      return (from: now, to: now);
  }
}

class SalesListNotifier extends Notifier<SalesListState> {
  static const _pageSize = 20;
  int _requestId = 0;

  @override
  SalesListState build() {
    final range = salesDateRangeForPreset(SalesDatePreset.thisMonth);
    Future.microtask(loadInitial);
    return SalesListState(
      isLoading: true,
      datePreset: SalesDatePreset.thisMonth,
      from: range.from,
      to: range.to,
    );
  }

  SaleRepository get _repo => ref.read(saleRepositoryProvider);

  Future<void> loadInitial() => _load(page: 1, replace: true);

  Future<void> refresh() => _load(page: 1, replace: true);

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.isLoading) return;
    await _load(page: state.page + 1, replace: false);
  }

  void setDatePreset(SalesDatePreset preset) {
    if (preset == SalesDatePreset.custom) return;
    if (state.datePreset == preset) return;
    final range = salesDateRangeForPreset(preset);
    state = state.copyWith(
      datePreset: preset,
      from: range.from,
      to: range.to,
    );
    _load(page: 1, replace: true);
  }

  void setCustomDateRange(DateTime from, DateTime to) {
    state = state.copyWith(
      datePreset: SalesDatePreset.custom,
      from: _dateOnly(from),
      to: _dateOnly(to),
    );
    _load(page: 1, replace: true);
  }

  void setPaymentMode(PaymentMode? mode) {
    if (state.paymentMode == mode) return;
    state = state.copyWith(paymentMode: mode);
    _load(page: 1, replace: true);
  }

  void setCustomer({String? id, String? name}) {
    if (state.customerId == id) return;
    state = state.copyWith(customerId: id, customerName: name);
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
        page: page,
        limit: _pageSize,
        from: state.from,
        to: state.to,
        paymentMode: state.paymentMode,
        customerId: state.customerId,
      );
      if (requestId != _requestId) return;

      state = state.copyWith(
        items: replace ? result.items : [...state.items, ...result.items],
        page: result.page,
        hasMore: result.hasMore,
        totalCount: result.total,
        filterTotalAmount: result.filterTotalAmount,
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

final salesListProvider =
    NotifierProvider.autoDispose<SalesListNotifier, SalesListState>(
  SalesListNotifier.new,
);

final saleDetailProvider =
    FutureProvider.autoDispose.family<Sale, String>((ref, saleId) {
  return ref.watch(saleRepositoryProvider).getById(saleId);
});

/// Invalidates list, dashboard, stock, books, and customer data after void/create.
void invalidateAfterSaleMutation(
  WidgetRef ref, {
  String? saleId,
  String? customerId,
}) {
  ref.invalidate(salesListProvider);
  ref.invalidate(dashboardProvider);
  ref.invalidate(productsListProvider);
  ref.invalidate(productBatchesProvider);
  ref.invalidate(productStockHistoryProvider);
  ref.invalidate(productDetailProvider);
  if (saleId != null) {
    ref.invalidate(saleDetailProvider(saleId));
  }
  ref.invalidate(customersListProvider);
  if (customerId != null && customerId.isNotEmpty) {
    ref.invalidate(customerDetailProvider(customerId));
    ref.invalidate(customerLedgerProvider(customerId));
    ref.invalidate(customerSalesProvider(customerId));
  }
  ref.invalidate(creditBookProvider);
  ref.invalidate(bookLedgerProvider(BookLedgerKind.cash));
  ref.invalidate(bookLedgerProvider(BookLedgerKind.upi));
  invalidateReportProviders(ref);
}
