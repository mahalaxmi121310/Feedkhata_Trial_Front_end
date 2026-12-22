import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/number_utils.dart';
import '../data/api_book_repository.dart';
import '../domain/book_repository.dart';
import '../domain/models/book_summary.dart';
import '../domain/models/credit_book_item.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return ApiBookRepository(ref.watch(dioProvider));
});

enum BooksDatePreset { today, last7Days, thisMonth, custom }

enum BookLedgerKind { cash, upi }

({DateTime from, DateTime to}) booksDateRangeForPreset(BooksDatePreset preset) {
  final now = _dateOnly(DateTime.now());
  switch (preset) {
    case BooksDatePreset.today:
      return (from: now, to: now);
    case BooksDatePreset.last7Days:
      return (from: now.subtract(const Duration(days: 6)), to: now);
    case BooksDatePreset.thisMonth:
      return (from: DateTime(now.year, now.month, 1), to: now);
    case BooksDatePreset.custom:
      return (from: now, to: now);
  }
}

class BookLedgerState {
  const BookLedgerState({
    this.summary,
    this.datePreset = BooksDatePreset.thisMonth,
    this.from,
    this.to,
    this.isLoading = false,
    this.errorMessage,
  });

  final BookSummary? summary;
  final BooksDatePreset datePreset;
  final DateTime? from;
  final DateTime? to;
  final bool isLoading;
  final String? errorMessage;

  BookLedgerState copyWith({
    Object? summary = _unset,
    BooksDatePreset? datePreset,
    Object? from = _unset,
    Object? to = _unset,
    bool? isLoading,
    Object? errorMessage = _unset,
  }) {
    return BookLedgerState(
      summary: identical(summary, _unset)
          ? this.summary
          : summary as BookSummary?,
      datePreset: datePreset ?? this.datePreset,
      from: identical(from, _unset) ? this.from : from as DateTime?,
      to: identical(to, _unset) ? this.to : to as DateTime?,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  static const Object _unset = Object();
}

class BookLedgerNotifier extends Notifier<BookLedgerState> {
  BookLedgerNotifier(this.kind);

  final BookLedgerKind kind;
  int _requestId = 0;

  @override
  BookLedgerState build() {
    final range = booksDateRangeForPreset(BooksDatePreset.thisMonth);
    Future.microtask(loadInitial);
    return BookLedgerState(
      isLoading: true,
      datePreset: BooksDatePreset.thisMonth,
      from: range.from,
      to: range.to,
    );
  }

  BookRepository get _repo => ref.read(bookRepositoryProvider);

  Future<void> loadInitial() => _load();

  Future<void> refresh() => _load();

  void setDatePreset(BooksDatePreset preset) {
    if (preset == BooksDatePreset.custom) return;
    if (state.datePreset == preset) return;
    final range = booksDateRangeForPreset(preset);
    state = state.copyWith(
      datePreset: preset,
      from: range.from,
      to: range.to,
    );
    _load();
  }

  void setCustomDateRange(DateTime from, DateTime to) {
    state = state.copyWith(
      datePreset: BooksDatePreset.custom,
      from: _dateOnly(from),
      to: _dateOnly(to),
    );
    _load();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final summary = kind == BookLedgerKind.cash
          ? await _repo.cashBook(from: state.from, to: state.to)
          : await _repo.upiBook(from: state.from, to: state.to);
      if (requestId != _requestId) return;
      state = state.copyWith(
        summary: summary,
        isLoading: false,
        errorMessage: null,
      );
    } on AppException catch (e) {
      if (requestId != _requestId) return;
      state = state.copyWith(isLoading: false, errorMessage: e.userMessage);
    } catch (_) {
      if (requestId != _requestId) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.unknownError,
      );
    }
  }
}

final bookLedgerProvider =
    NotifierProvider.family<BookLedgerNotifier, BookLedgerState, BookLedgerKind>(
  BookLedgerNotifier.new,
);

class CreditBookState {
  const CreditBookState({
    this.items = const [],
    this.totalDue = 0,
    this.totalPayables = 0,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<CreditBookItem> items;
  final double totalDue;
  final double totalPayables;
  final bool isLoading;
  final String? errorMessage;

  CreditBookState copyWith({
    List<CreditBookItem>? items,
    double? totalDue,
    double? totalPayables,
    bool? isLoading,
    Object? errorMessage = _unset,
  }) {
    return CreditBookState(
      items: items ?? this.items,
      totalDue: totalDue ?? this.totalDue,
      totalPayables: totalPayables ?? this.totalPayables,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  static const Object _unset = Object();
}

class CreditBookNotifier extends Notifier<CreditBookState> {
  int _requestId = 0;

  @override
  CreditBookState build() {
    Future.microtask(loadInitial);
    return const CreditBookState(isLoading: true);
  }

  BookRepository get _repo => ref.read(bookRepositoryProvider);

  Future<void> loadInitial() => _load();

  Future<void> refresh() => _load();

  Future<void> _load() async {
    final requestId = ++_requestId;
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final all = await _repo.creditBook();
      if (requestId != _requestId) return;

      final open = all.where((e) => e.amount > 0).toList()
        ..sort((a, b) {
          final typeOrder = _partyOrder(a).compareTo(_partyOrder(b));
          if (typeOrder != 0) return typeOrder;
          return b.amount.compareTo(a.amount);
        });
      final customerTotal = open
          .where((e) => e.partyType != 'supplier')
          .fold<double>(0, (sum, e) => sum + e.amount);
      final payableTotal = open
          .where((e) => e.partyType == 'supplier')
          .fold<double>(0, (sum, e) => sum + e.amount);

      state = state.copyWith(
        items: open,
        totalDue: NumberUtils.roundMoney(customerTotal),
        totalPayables: NumberUtils.roundMoney(payableTotal),
        isLoading: false,
        errorMessage: null,
      );
    } on AppException catch (e) {
      if (requestId != _requestId) return;
      state = state.copyWith(isLoading: false, errorMessage: e.userMessage);
    } catch (_) {
      if (requestId != _requestId) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: AppStrings.unknownError,
      );
    }
  }
}

int _partyOrder(CreditBookItem item) =>
    item.partyType == 'supplier' ? 1 : 0;

final creditBookProvider =
    NotifierProvider<CreditBookNotifier, CreditBookState>(CreditBookNotifier.new);
