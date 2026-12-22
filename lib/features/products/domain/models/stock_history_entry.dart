import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

String _historyType(String raw) {
  return switch (raw) {
    'purchase_in' => 'purchase',
    'sale_out' => 'sale',
    _ => raw,
  };
}

class StockHistoryEntry extends Equatable {
  const StockHistoryEntry({
    required this.id,
    required this.date,
    required this.type,
    required this.qtyChange,
    this.batchId,
    this.reference,
    this.reason,
    this.balanceAfter,
  });

  final String id;
  final DateTime date;
  final String type;
  final double qtyChange;
  final String? batchId;
  final String? reference;
  final String? reason;
  final double? balanceAfter;

  StockHistoryEntry copyWith({
    String? id,
    DateTime? date,
    String? type,
    double? qtyChange,
    String? batchId,
    String? reference,
    String? reason,
    double? balanceAfter,
  }) {
    return StockHistoryEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      qtyChange: qtyChange ?? this.qtyChange,
      batchId: batchId ?? this.batchId,
      reference: reference ?? this.reference,
      reason: reason ?? this.reason,
      balanceAfter: balanceAfter ?? this.balanceAfter,
    );
  }

  factory StockHistoryEntry.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'] as String? ??
        (json.containsKey('qty_change') ? 'adjustment' : '');
    return StockHistoryEntry(
      id: json['id'] as String? ?? '',
      date: DateFormatter.parseApiStrict(json['date'] ?? json['adjustment_date']),
      type: _historyType(rawType),
      qtyChange: NumberUtils.readDouble(json['qty_change'] ?? json['qty']),
      batchId: json['batch_id'] as String?,
      reference: json['reference'] as String?,
      reason: json['reason'] as String?,
      balanceAfter: NumberUtils.readDoubleOrNull(
        json['balance_after'] ?? json['qty_remaining'],
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String().split('T').first,
        'type': type,
        'qty_change': NumberUtils.roundQty(qtyChange),
        'batch_id': batchId,
        'reference': reference,
        'reason': reason,
        'balance_after':
            balanceAfter == null ? null : NumberUtils.roundQty(balanceAfter!),
      };

  @override
  List<Object?> get props => [
        id,
        date,
        type,
        qtyChange,
        batchId,
        reference,
        reason,
        balanceAfter,
      ];
}
