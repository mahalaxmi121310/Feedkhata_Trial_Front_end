import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

class TopCustomerItem extends Equatable {
  const TopCustomerItem({
    required this.customerId,
    required this.customerName,
    this.totalAmount = 0,
    this.saleCount = 0,
  });

  final String customerId;
  final String customerName;
  final double totalAmount;
  final int saleCount;

  factory TopCustomerItem.fromJson(Map<String, dynamic> json) {
    return TopCustomerItem(
      customerId: json['customer_id'] as String? ?? '',
      customerName:
          json['customer_name'] as String? ?? json['name'] as String? ?? '',
      totalAmount: NumberUtils.readDouble(json['total_amount']),
      saleCount: NumberUtils.readInt(json['sale_count']),
    );
  }

  Map<String, dynamic> toJson() => {
        'customer_id': customerId,
        'customer_name': customerName,
        'total_amount': NumberUtils.roundMoney(totalAmount),
        'sale_count': saleCount,
      };

  @override
  List<Object?> get props =>
      [customerId, customerName, totalAmount, saleCount];
}

class TopCustomersReport extends Equatable {
  const TopCustomersReport({this.items = const [], this.from, this.to});

  final List<TopCustomerItem> items;
  final DateTime? from;
  final DateTime? to;

  TopCustomersReport copyWith({
    List<TopCustomerItem>? items,
    DateTime? from,
    DateTime? to,
  }) {
    return TopCustomersReport(
      items: items ?? this.items,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  factory TopCustomersReport.fromJson(Map<String, dynamic> json) {
    final raw = json['items'] as List<dynamic>? ??
        json['customers'] as List<dynamic>? ??
        const [];
    return TopCustomersReport(
      items: [
        for (final item in raw)
          if (item is Map)
            TopCustomerItem.fromJson(Map<String, dynamic>.from(item)),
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
