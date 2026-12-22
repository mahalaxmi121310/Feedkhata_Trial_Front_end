import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class StockAdjustmentDraft extends Equatable {
  const StockAdjustmentDraft({
    required this.batchId,
    required this.qtyChange,
    required this.reason,
    required this.adjustmentDate,
  });

  final String batchId;
  final double qtyChange;
  final String reason;
  final DateTime adjustmentDate;

  StockAdjustmentDraft copyWith({
    String? batchId,
    double? qtyChange,
    String? reason,
    DateTime? adjustmentDate,
  }) {
    return StockAdjustmentDraft(
      batchId: batchId ?? this.batchId,
      qtyChange: qtyChange ?? this.qtyChange,
      reason: reason ?? this.reason,
      adjustmentDate: adjustmentDate ?? this.adjustmentDate,
    );
  }

  factory StockAdjustmentDraft.fromJson(Map<String, dynamic> json) {
    return StockAdjustmentDraft(
      batchId: json['batch_id'] as String,
      qtyChange: NumberUtils.readDouble(json['qty_change']),
      reason: json['reason'] as String,
      adjustmentDate: DateTime.parse(json['adjustment_date'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'batch_id': batchId,
        'qty_change': NumberUtils.roundQty(qtyChange),
        'reason': reason,
        'adjustment_date':
            adjustmentDate.toIso8601String().split('T').first,
      };

  @override
  List<Object?> get props => [batchId, qtyChange, reason, adjustmentDate];
}
