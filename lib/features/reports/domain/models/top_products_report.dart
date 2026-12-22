import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

class TopProductItem extends Equatable {
  const TopProductItem({
    required this.productId,
    required this.productName,
    this.qtySold = 0,
    this.revenue = 0,
  });

  final String productId;
  final String productName;
  final double qtySold;
  final double revenue;

  factory TopProductItem.fromJson(Map<String, dynamic> json) {
    return TopProductItem(
      productId: json['product_id'] as String? ?? '',
      productName:
          json['product_name'] as String? ?? json['name'] as String? ?? '',
      qtySold: NumberUtils.readDouble(json['qty_sold'] ?? json['qty']),
      revenue: NumberUtils.readDouble(json['revenue']),
    );
  }

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'product_name': productName,
        'qty_sold': NumberUtils.roundQty(qtySold),
        'revenue': NumberUtils.roundMoney(revenue),
      };

  @override
  List<Object?> get props => [productId, productName, qtySold, revenue];
}

class TopProductsReport extends Equatable {
  const TopProductsReport({this.items = const [], this.from, this.to});

  final List<TopProductItem> items;
  final DateTime? from;
  final DateTime? to;

  TopProductsReport copyWith({
    List<TopProductItem>? items,
    DateTime? from,
    DateTime? to,
  }) {
    return TopProductsReport(
      items: items ?? this.items,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  factory TopProductsReport.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ??
        json['products'] as List<dynamic>? ??
        const [];
    return TopProductsReport(
      items: [
        for (final item in raw)
          if (item is Map)
            TopProductItem.fromJson(Map<String, dynamic>.from(item)),
      ],
      from: DateFormatter.parseApi(json['from']),
      to: DateFormatter.parseApi(json['to']),
    );
  }

  Map<String, dynamic> toJson() => {
        'items': items.map((e) => e.toJson()).toList(),
        'from': from?.toIso8601String().split('T').first,
        'to': to?.toIso8601String().split('T').first,
      };

  @override
  List<Object?> get props => [items, from, to];
}
