import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class DueItem extends Equatable {
  const DueItem({
    required this.partyId,
    required this.partyName,
    required this.partyType,
    required this.amount,
  });

  final String partyId;
  final String partyName;
  /// `customer` or `supplier`.
  final String partyType;
  final double amount;

  factory DueItem.fromJson(Map<String, dynamic> json) {
    return DueItem(
      partyId: json['party_id'] as String? ??
          json['id'] as String? ??
          '',
      partyName: json['party_name'] as String? ??
          json['name'] as String? ??
          '',
      partyType: json['party_type'] as String? ?? '',
      amount: NumberUtils.readDouble(
        json['amount'] ?? json['due_amount'] ?? json['payable_amount'],
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'party_id': partyId,
        'party_name': partyName,
        'party_type': partyType,
        'amount': NumberUtils.roundMoney(amount),
      };

  @override
  List<Object?> get props => [partyId, partyName, partyType, amount];
}

class DuesReport extends Equatable {
  const DuesReport({
    this.items = const [],
    this.totalCustomerDues = 0,
    this.totalSupplierPayables = 0,
  });

  final List<DueItem> items;
  final double totalCustomerDues;
  final double totalSupplierPayables;

  DuesReport copyWith({
    List<DueItem>? items,
    double? totalCustomerDues,
    double? totalSupplierPayables,
  }) {
    return DuesReport(
      items: items ?? this.items,
      totalCustomerDues: totalCustomerDues ?? this.totalCustomerDues,
      totalSupplierPayables:
          totalSupplierPayables ?? this.totalSupplierPayables,
    );
  }

  factory DuesReport.fromJson(Map<String, dynamic> json) {
    final customers = json['customers'];
    final suppliers = json['suppliers'];
    if (customers is List || suppliers is List) {
      return DuesReport(
        items: [
          ..._dueItems(customers, 'customer'),
          ..._dueItems(suppliers, 'supplier'),
        ],
        totalCustomerDues: NumberUtils.readDouble(
          json['total_dues'] ?? json['total_customer_dues'],
        ),
        totalSupplierPayables: NumberUtils.readDouble(
          json['total_supplier_payables'] ?? json['total_payables'],
        ),
      );
    }
    final raw = json['items'] as List<dynamic>? ?? const [];
    return DuesReport(
      items: [
        for (final item in raw)
          if (item is Map) DueItem.fromJson(Map<String, dynamic>.from(item)),
      ],
      totalCustomerDues: NumberUtils.readDouble(json['total_customer_dues']),
      totalSupplierPayables: NumberUtils.readDouble(
        json['total_supplier_payables'],
      ),
    );
  }

  static List<DueItem> _dueItems(Object? raw, String partyType) {
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map)
          DueItem.fromJson({
            ...Map<String, dynamic>.from(item),
            'party_type':
                (item['party_type'] as String?)?.isNotEmpty == true
                    ? item['party_type']
                    : partyType,
          }),
    ];
  }

  Map<String, dynamic> toJson() => {
        'items': items.map((e) => e.toJson()).toList(),
        'total_customer_dues': NumberUtils.roundMoney(totalCustomerDues),
        'total_supplier_payables':
            NumberUtils.roundMoney(totalSupplierPayables),
      };

  @override
  List<Object?> get props =>
      [items, totalCustomerDues, totalSupplierPayables];
}
