import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class PurchaseItem extends Equatable {
  const PurchaseItem({
    required this.productId,
    this.productName,
    required this.qty,
    required this.purchasePrice,
    required this.sellingPrice,
  });

  final String productId;
  final String? productName;
  final double qty;
  final double purchasePrice;
  final double sellingPrice;

  PurchaseItem copyWith({
    String? productId,
    String? productName,
    double? qty,
    double? purchasePrice,
    double? sellingPrice,
  }) {
    return PurchaseItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      qty: qty ?? this.qty,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
    );
  }

  factory PurchaseItem.fromJson(Map<String, dynamic> json) {
    return PurchaseItem(
      productId: json['product_id'] as String,
      productName: json['product_name'] as String?,
      qty: NumberUtils.readDouble(json['qty']),
      purchasePrice: NumberUtils.readDouble(json['purchase_price']),
      sellingPrice: NumberUtils.readDouble(json['selling_price']),
    );
  }

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'product_name': productName,
        'qty': NumberUtils.roundQty(qty),
        'purchase_price': NumberUtils.roundMoney(purchasePrice),
        'selling_price': NumberUtils.roundMoney(sellingPrice),
      };

  Map<String, dynamic> toInputJson() => {
        'product_id': productId,
        'qty': NumberUtils.roundQty(qty),
        'purchase_price': NumberUtils.roundMoney(purchasePrice),
        'selling_price': NumberUtils.roundMoney(sellingPrice),
      };

  @override
  List<Object?> get props =>
      [productId, productName, qty, purchasePrice, sellingPrice];
}
