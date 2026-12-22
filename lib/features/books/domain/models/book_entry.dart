import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

String _bookSourceType(String raw) {
  return switch (raw) {
    'supplier_payment' || 'customer_payment' => 'payment',
    _ => raw,
  };
}

class BookEntry extends Equatable {
  const BookEntry({
    required this.date,
    required this.type,
    required this.reference,
    this.partyName,
    this.amountIn = 0,
    this.amountOut = 0,
    this.note,
  });

  final DateTime date;
  final String type;
  final String reference;
  final String? partyName;
  final double amountIn;
  final double amountOut;
  final String? note;

  BookEntry copyWith({
    DateTime? date,
    String? type,
    String? reference,
    String? partyName,
    double? amountIn,
    double? amountOut,
    String? note,
  }) {
    return BookEntry(
      date: date ?? this.date,
      type: type ?? this.type,
      reference: reference ?? this.reference,
      partyName: partyName ?? this.partyName,
      amountIn: amountIn ?? this.amountIn,
      amountOut: amountOut ?? this.amountOut,
      note: note ?? this.note,
    );
  }

  factory BookEntry.fromJson(Map<String, dynamic> json) {
    final direction = json['direction'] as String?;
    final amount = NumberUtils.readDouble(json['amount']);
    final amountIn = json.containsKey('amount_in')
        ? NumberUtils.readDouble(json['amount_in'])
        : (direction == 'in' ? amount : 0.0);
    final amountOut = json.containsKey('amount_out')
        ? NumberUtils.readDouble(json['amount_out'])
        : (direction == 'out' ? amount : 0.0);
    final rawType = json['source_type'] as String? ?? json['type'] as String? ?? '';
    return BookEntry(
      date: DateFormatter.parseApiStrict(json['entry_date'] ?? json['date']),
      type: _bookSourceType(rawType),
      reference: json['reference'] as String? ?? json['source_id'] as String? ?? '',
      partyName: json['party_name'] as String?,
      amountIn: amountIn,
      amountOut: amountOut,
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String().split('T').first,
        'type': type,
        'reference': reference,
        'party_name': partyName,
        'amount_in': NumberUtils.roundMoney(amountIn),
        'amount_out': NumberUtils.roundMoney(amountOut),
        'note': note,
      };

  @override
  List<Object?> get props =>
      [date, type, reference, partyName, amountIn, amountOut, note];
}
