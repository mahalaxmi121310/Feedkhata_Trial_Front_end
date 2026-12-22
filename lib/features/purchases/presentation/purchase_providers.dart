import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/domain/payment_mode.dart';
import '../../../core/errors/app_exception.dart';
import '../../books/presentation/book_providers.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../products/presentation/product_providers.dart';
import '../../reports/presentation/report_providers.dart';
import '../../suppliers/presentation/supplier_providers.dart';
import '../data/api_purchase_repository.dart';
import '../domain/models/purchase.dart';
import '../domain/purchase_repository.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

final purchaseRepositoryProvider = Provider<PurchaseRepository>((ref) {
  return ApiPurchaseRepository(ref.watch(dioProvider));
});

enum PurchasesDatePreset { today, last7Days, thisMonth, custom }

class PurchasesListState {
  const PurchasesListState({
    this.items = const [],
    this.datePreset = PurchasesDatePreset.thisMonth,
    this.from,
    this.to,
    this.paymentMode,
    this.supplierId,
    this.supplierName,
    this.page = 0,
    this.hasMore = false,
    this.totalCount = 0,
    this.filterTotalAmount,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final List<Purchase> items;
  final PurchasesDatePreset datePreset;
  final DateTime? from;
  final DateTime? to;
  final PaymentMode? paymentMode;
  final String? supplierId;
  final String? supplierName;
  final int page;
  final bool hasMore;
  final int totalCount;
  final double? filterTotalAmount;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get hasActiveFilters =>
      datePreset != PurchasesDatePreset.thisMonth ||
      paymentMode != null ||
      (supplierId != null && supplierId!.isNotEmpty);

  PurchasesListState copyWith({
    List<Purchase>? items,
    PurchasesDatePreset? datePreset,
    Object? from = _unset,
    Object? to = _unset,
    Object? paymentMode = _unset,
    Object? supplierId = _unset,
    Object? supplierName = _unset,
    int? page,
    bool? hasMore,
    int? totalCount,
    Object? filterTotalAmount = _unset,
    bool? isLoading,
    bool? isLoadingMore,
    Object? errorMessage = _unset,
  }) {
    return PurchasesListState(
      items: items ?? this.items,
      datePreset: datePreset ?? this.datePreset,
      from: identical(from, _unset) ? this.from : from as DateTime?,
      to: identical(to, _unset) ? this.to : to as DateTime?,
      paymentMode: identical(paymentMode, _unset)
          ? this.paymentMode
          : paymentMode as PaymentMode?,
      supplierId: identical(supplierId, _unset)
          ? this.supplierId
          : supplierId as String?,
      supplierName: identical(supplierName, _unset)
          ? this.supplierName
          : supplierName as String?,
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

({DateTime from, DateTime to}) purchasesDateRangeForPreset(
  PurchasesDatePreset preset,
) {
  final now = _dateOnly(DateTime.now());
  switch (preset) {
    case PurchasesDatePreset.today:
      return (from: now, to: now);
    case PurchasesDatePreset.last7Days:
      return (from: now.subtract(const Duration(days: 6)), to: now);
    case PurchasesDatePreset.thisMonth:
      return (from: DateTime(now.year, now.month, 1), to: now);
    case PurchasesDatePreset.custom:
      return (from: now, to: now);
  }
}

class PurchasesListNotifier extends Notifier<PurchasesListState> {
  static const _pageSize = 20;
  int _requestId = 0;

  @override
  PurchasesListState build() {
    final range = purchasesDateRangeForPreset(PurchasesDatePreset.thisMonth);
    Future.microtask(loadInitial);
    return PurchasesListState(
      isLoading: true,
      datePreset: PurchasesDatePreset.thisMonth,
      from: range.from,
      to: range.to,
    );
  }

  PurchaseRepository get _repo => ref.read(purchaseRepositoryProvider);

  Future<void> loadInitial() => _load(page: 1, replace: true);

  Future<void> refresh() => _load(page: 1, replace: true);

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.isLoading) return;
    await _load(page: state.page + 1, replace: false);
  }

  void setDatePreset(PurchasesDatePreset preset) {
    if (preset == PurchasesDatePreset.custom) return;
    if (state.datePreset == preset) return;
    final range = purchasesDateRangeForPreset(preset);
    state = state.copyWith(
      datePreset: preset,
      from: range.from,
      to: range.to,
    );
    _load(page: 1, replace: true);
  }

  void setCustomDateRange(DateTime from, DateTime to) {
    state = state.copyWith(
      datePreset: PurchasesDatePreset.custom,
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

  void setSupplier({String? id, String? name}) {
    if (state.supplierId == id) return;
    state = state.copyWith(supplierId: id, supplierName: name);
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
        supplierId: state.supplierId,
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

final purchasesListProvider =
    NotifierProvider.autoDispose<PurchasesListNotifier, PurchasesListState>(
  PurchasesListNotifier.new,
);

final purchaseDetailProvider =
    FutureProvider.autoDispose.family<Purchase, String>((ref, purchaseId) {
  return ref.watch(purchaseRepositoryProvider).getById(purchaseId);
});

/// Invalidates purchases, products/batches, suppliers, books, and dashboard.
void invalidateAfterPurchaseMutation(
  WidgetRef ref, {
  String? purchaseId,
  String? supplierId,
}) {
  ref.invalidate(purchasesListProvider);
  ref.invalidate(dashboardProvider);
  ref.invalidate(productsListProvider);
  ref.invalidate(productBatchesProvider);
  ref.invalidate(productStockHistoryProvider);
  ref.invalidate(productDetailProvider);
  if (purchaseId != null) {
    ref.invalidate(purchaseDetailProvider(purchaseId));
  }
  ref.invalidate(suppliersListProvider);
  if (supplierId != null && supplierId.isNotEmpty) {
    ref.invalidate(supplierDetailProvider(supplierId));
    ref.invalidate(supplierLedgerProvider(supplierId));
    ref.invalidate(supplierPurchasesProvider(supplierId));
  }
  ref.invalidate(bookLedgerProvider(BookLedgerKind.cash));
  ref.invalidate(bookLedgerProvider(BookLedgerKind.upi));
  invalidateReportProviders(ref);
}
