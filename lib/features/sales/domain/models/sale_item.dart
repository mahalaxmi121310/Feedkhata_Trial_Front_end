import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';
import 'sale_allocation.dart';

class SaleItem extends Equatable {
  const SaleItem({
    required this.productId,
    this.productName,
    required this.qty,
    required this.lineTotal,
    this.allocations = const [],
  });

  final String productId;
  final String? productName;
  final double qty;
  final double lineTotal;
  final List<SaleAllocation> allocations;

  SaleItem copyWith({
    String? productId,
    String? productName,
    double? qty,
    double? lineTotal,
    List<SaleAllocation>? allocations,
  }) {
    return SaleItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      qty: qty ?? this.qty,
      lineTotal: lineTotal ?? this.lineTotal,
      allocations: allocations ?? this.allocations,
    );
  }

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    final raw = json['allocations'] as List<dynamic>? ?? const [];
    return SaleItem(
      productId: json['product_id'] as String,
      productName: json['product_name'] as String?,
      qty: NumberUtils.readDouble(json['qty']),
      lineTotal: NumberUtils.readDouble(json['line_total']),
      allocations: [
        for (final item in raw)
          if (item is Map)
            SaleAllocation.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'product_name': productName,
        'qty': NumberUtils.roundQty(qty),
        'line_total': NumberUtils.roundMoney(lineTotal),
        'allocations': allocations.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props =>
      [productId, productName, qty, lineTotal, allocations];
}
