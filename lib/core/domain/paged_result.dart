import 'package:equatable/equatable.dart';

class PagedResult<T> extends Equatable {
  const PagedResult({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    this.filterTotalAmount,
  });

  final List<T> items;
  final int page;
  final int limit;
  final int total;

  /// Optional sum for the active filter (`meta.total_amount` when present).
  final double? filterTotalAmount;

  bool get hasMore => page * limit < total;

  PagedResult<T> copyWith({
    List<T>? items,
    int? page,
    int? limit,
    int? total,
    Object? filterTotalAmount = _unset,
  }) {
    return PagedResult<T>(
      items: items ?? this.items,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      total: total ?? this.total,
      filterTotalAmount: identical(filterTotalAmount, _unset)
          ? this.filterTotalAmount
          : filterTotalAmount as double?,
    );
  }

  static const Object _unset = Object();

  @override
  List<Object?> get props => [items, page, limit, total, filterTotalAmount];
}
