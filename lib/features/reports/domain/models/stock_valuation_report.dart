import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class StockValuationItem extends Equatable {
  const StockValuationItem({
    required this.productId,
    required this.productName,
    this.qty = 0,
    this.unitValue = 0,
    this.totalValue = 0,
  });

  final String productId;
  final String productName;
  final double qty;
  final double unitValue;
  final double totalValue;

  factory StockValuationItem.fromJson(Map<String, dynamic> json) {
    return StockValuationItem(
      productId: json['product_id'] as String? ?? '',
      productName: json['product_name'] as String? ?? '',
      qty: NumberUtils.readDouble(json['qty'] ?? json['qty_remaining']),
      unitValue: NumberUtils.readDouble(
        json['unit_value'] ?? json['purchase_price'],
      ),
      totalValue: NumberUtils.readDouble(json['total_value'] ?? json['value']),
    );
  }

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'product_name': productName,
        'qty': NumberUtils.roundQty(qty),
        'unit_value': NumberUtils.roundMoney(unitValue),
        'total_value': NumberUtils.roundMoney(totalValue),
      };

  @override
  List<Object?> get props =>
      [productId, productName, qty, unitValue, totalValue];
}

class StockValuationReport extends Equatable {
  const StockValuationReport({
    this.items = const [],
    this.totalValue = 0,
  });

  final List<StockValuationItem> items;
  final double totalValue;

  StockValuationReport copyWith({
    List<StockValuationItem>? items,
    double? totalValue,
  }) {
    return StockValuationReport(
      items: items ?? this.items,
      totalValue: totalValue ?? this.totalValue,
    );
  }

  factory StockValuationReport.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ?? const [];
    return StockValuationReport(
      items: [
        for (final item in raw)
          if (item is Map)
            StockValuationItem.fromJson(Map<String, dynamic>.from(item)),
      ],
      totalValue: NumberUtils.readDouble(json['total_value']),
    );
  }

  Map<String, dynamic> toJson() => {
        'items': items.map((e) => e.toJson()).toList(),
        'total_value': NumberUtils.roundMoney(totalValue),
      };

  @override
  List<Object?> get props => [items, totalValue];
}
