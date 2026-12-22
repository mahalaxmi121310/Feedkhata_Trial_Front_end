import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';
import 'book_entry.dart';

class BookSummary extends Equatable {
  const BookSummary({
    required this.opening,
    required this.closing,
    this.entries = const [],
    this.totalIn = 0,
    this.totalOut = 0,
  });

  final double opening;
  final double closing;
  final List<BookEntry> entries;
  final double totalIn;
  final double totalOut;

  BookSummary copyWith({
    double? opening,
    double? closing,
    List<BookEntry>? entries,
    double? totalIn,
    double? totalOut,
  }) {
    return BookSummary(
      opening: opening ?? this.opening,
      closing: closing ?? this.closing,
      entries: entries ?? this.entries,
      totalIn: totalIn ?? this.totalIn,
      totalOut: totalOut ?? this.totalOut,
    );
  }

  factory BookSummary.fromJson(Map<String, dynamic> json) {
    final raw = json['entries'] as List<dynamic>? ?? const [];
    final entries = [
      for (final item in raw)
        if (item is Map) BookEntry.fromJson(Map<String, dynamic>.from(item)),
    ];
    final totalIn = json.containsKey('total_in')
        ? NumberUtils.readDouble(json['total_in'])
        : entries.fold<double>(0, (sum, entry) => sum + entry.amountIn);
    final totalOut = json.containsKey('total_out')
        ? NumberUtils.readDouble(json['total_out'])
        : entries.fold<double>(0, (sum, entry) => sum + entry.amountOut);
    return BookSummary(
      opening: NumberUtils.readDouble(
        json['opening_balance'] ?? json['opening'],
      ),
      closing: NumberUtils.readDouble(
        json['closing_balance'] ?? json['closing'],
      ),
      entries: entries,
      totalIn: totalIn,
      totalOut: totalOut,
    );
  }

  Map<String, dynamic> toJson() => {
        'opening': NumberUtils.roundMoney(opening),
        'closing': NumberUtils.roundMoney(closing),
        'entries': entries.map((e) => e.toJson()).toList(),
        'total_in': NumberUtils.roundMoney(totalIn),
        'total_out': NumberUtils.roundMoney(totalOut),
      };

  @override
  List<Object?> get props => [opening, closing, entries, totalIn, totalOut];
}
