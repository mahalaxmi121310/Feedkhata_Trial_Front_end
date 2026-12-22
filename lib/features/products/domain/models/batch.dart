import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

class Batch extends Equatable {
  const Batch({
    required this.id,
    required this.productId,
    this.supplierId,
    this.supplierName,
    required this.qtyPurchased,
    required this.qtyRemaining,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.purchaseDate,
  });

  final String id;
  final String productId;
  final String? supplierId;
  final String? supplierName;
  final double qtyPurchased;
  final double qtyRemaining;
  final double purchasePrice;
  final double sellingPrice;
  final DateTime purchaseDate;

  Batch copyWith({
    String? id,
    String? productId,
    String? supplierId,
    String? supplierName,
    double? qtyPurchased,
    double? qtyRemaining,
    double? purchasePrice,
    double? sellingPrice,
    DateTime? purchaseDate,
  }) {
    return Batch(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      qtyPurchased: qtyPurchased ?? this.qtyPurchased,
      qtyRemaining: qtyRemaining ?? this.qtyRemaining,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      purchaseDate: purchaseDate ?? this.purchaseDate,
    );
  }

  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      supplierId: json['supplier_id'] as String?,
      supplierName: json['supplier_name'] as String?,
      qtyPurchased: NumberUtils.readDouble(json['qty_purchased']),
      qtyRemaining: NumberUtils.readDouble(json['qty_remaining']),
      purchasePrice: NumberUtils.readDouble(json['purchase_price']),
      sellingPrice: NumberUtils.readDouble(json['selling_price']),
      purchaseDate: DateFormatter.parseApiStrict(json['purchase_date']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'supplier_id': supplierId,
        'supplier_name': supplierName,
        'qty_purchased': NumberUtils.roundQty(qtyPurchased),
        'qty_remaining': NumberUtils.roundQty(qtyRemaining),
        'purchase_price': NumberUtils.roundMoney(purchasePrice),
        'selling_price': NumberUtils.roundMoney(sellingPrice),
        'purchase_date': purchaseDate.toIso8601String().split('T').first,
      };

  @override
  List<Object?> get props => [
        id,
        productId,
        supplierId,
        supplierName,
        qtyPurchased,
        qtyRemaining,
        purchasePrice,
        sellingPrice,
        purchaseDate,
      ];
}
