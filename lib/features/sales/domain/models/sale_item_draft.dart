import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class SaleItemDraft extends Equatable {
  const SaleItemDraft({
    required this.productId,
    required this.qty,
    this.overrideRate,
  });

  final String productId;
  final double qty;
  final double? overrideRate;

  SaleItemDraft copyWith({
    String? productId,
    double? qty,
    double? overrideRate,
    bool clearOverrideRate = false,
  }) {
    return SaleItemDraft(
      productId: productId ?? this.productId,
      qty: qty ?? this.qty,
      overrideRate:
          clearOverrideRate ? null : (overrideRate ?? this.overrideRate),
    );
  }

  factory SaleItemDraft.fromJson(Map<String, dynamic> json) {
    return SaleItemDraft(
      productId: json['product_id'] as String,
      qty: NumberUtils.readDouble(json['qty']),
      overrideRate: NumberUtils.readDoubleOrNull(json['override_rate']),
    );
  }

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'qty': NumberUtils.roundQty(qty),
        'override_rate': overrideRate == null
            ? null
            : NumberUtils.roundMoney(overrideRate!),
      };

  @override
  List<Object?> get props => [productId, qty, overrideRate];
}
