import 'package:equatable/equatable.dart';

import '../../../products/domain/models/product.dart';

class LowStockReport extends Equatable {
  const LowStockReport({this.items = const []});

  final List<Product> items;

  LowStockReport copyWith({List<Product>? items}) {
    return LowStockReport(items: items ?? this.items);
  }

  factory LowStockReport.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ??
        json['products'] as List<dynamic>? ??
        const [];
    return LowStockReport(
      items: [
        for (final item in raw)
          if (item is Map) Product.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'items': items.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props => [items];
}
