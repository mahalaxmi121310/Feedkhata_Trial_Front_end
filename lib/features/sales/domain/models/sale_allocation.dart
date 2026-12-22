import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class SaleAllocation extends Equatable {
  const SaleAllocation({
    required this.batchId,
    required this.qty,
    required this.rate,
    required this.purchasePriceAtSale,
  });

  final String batchId;
  final double qty;
  final double rate;
  final double purchasePriceAtSale;

  SaleAllocation copyWith({
    String? batchId,
    double? qty,
    double? rate,
    double? purchasePriceAtSale,
  }) {
    return SaleAllocation(
      batchId: batchId ?? this.batchId,
      qty: qty ?? this.qty,
      rate: rate ?? this.rate,
      purchasePriceAtSale: purchasePriceAtSale ?? this.purchasePriceAtSale,
    );
  }

  factory SaleAllocation.fromJson(Map<String, dynamic> json) {
    return SaleAllocation(
      batchId: json['batch_id'] as String,
      qty: NumberUtils.readDouble(json['qty']),
      rate: NumberUtils.readDouble(json['rate']),
      purchasePriceAtSale:
          NumberUtils.readDouble(json['purchase_price_at_sale']),
    );
  }

  Map<String, dynamic> toJson() => {
        'batch_id': batchId,
        'qty': NumberUtils.roundQty(qty),
        'rate': NumberUtils.roundMoney(rate),
        'purchase_price_at_sale':
            NumberUtils.roundMoney(purchasePriceAtSale),
      };

  @override
  List<Object?> get props => [batchId, qty, rate, purchasePriceAtSale];
}
