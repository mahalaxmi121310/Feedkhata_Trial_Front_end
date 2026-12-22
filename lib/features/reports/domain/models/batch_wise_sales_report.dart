import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

class BatchWiseSalesItem extends Equatable {
  const BatchWiseSalesItem({
    required this.batchId,
    required this.productId,
    this.productName,
    this.qtySold = 0,
    this.revenue = 0,
    this.profit = 0,
  });

  final String batchId;
  final String productId;
  final String? productName;
  final double qtySold;
  final double revenue;
  final double profit;

  factory BatchWiseSalesItem.fromJson(Map<String, dynamic> json) {
    final qty = NumberUtils.readDouble(json['qty_sold'] ?? json['qty']);
    final rate = NumberUtils.readDouble(json['rate']);
    final revenue = json.containsKey('revenue')
        ? NumberUtils.readDouble(json['revenue'])
        : NumberUtils.roundMoney(qty * rate);
    return BatchWiseSalesItem(
      batchId: json['batch_id'] as String? ?? '',
      productId: json['product_id'] as String? ?? '',
      productName: json['product_name'] as String?,
      qtySold: qty,
      revenue: revenue,
      profit: NumberUtils.readDouble(json['profit']),
    );
  }

  Map<String, dynamic> toJson() => {
        'batch_id': batchId,
        'product_id': productId,
        'product_name': productName,
        'qty_sold': NumberUtils.roundQty(qtySold),
        'revenue': NumberUtils.roundMoney(revenue),
        'profit': NumberUtils.roundMoney(profit),
      };

  @override
  List<Object?> get props =>
      [batchId, productId, productName, qtySold, revenue, profit];
}

class BatchWiseSalesReport extends Equatable {
  const BatchWiseSalesReport({
    this.items = const [],
    this.from,
    this.to,
  });

  final List<BatchWiseSalesItem> items;
  final DateTime? from;
  final DateTime? to;

  BatchWiseSalesReport copyWith({
    List<BatchWiseSalesItem>? items,
    DateTime? from,
    DateTime? to,
  }) {
    return BatchWiseSalesReport(
      items: items ?? this.items,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  factory BatchWiseSalesReport.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ?? const [];
    return BatchWiseSalesReport(
      items: [
        for (final item in raw)
          if (item is Map)
            BatchWiseSalesItem.fromJson(Map<String, dynamic>.from(item)),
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
