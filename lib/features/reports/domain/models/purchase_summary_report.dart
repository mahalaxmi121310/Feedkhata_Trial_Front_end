import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

class SupplierPurchaseTotal extends Equatable {
  const SupplierPurchaseTotal({
    required this.supplierId,
    required this.supplierName,
    this.amount = 0,
    this.purchaseCount = 0,
  });

  final String supplierId;
  final String supplierName;
  final double amount;
  final int purchaseCount;

  factory SupplierPurchaseTotal.fromJson(Map<String, dynamic> json) {
    return SupplierPurchaseTotal(
      supplierId: json['supplier_id'] as String? ?? '',
      supplierName:
          json['name'] as String? ?? json['supplier_name'] as String? ?? '',
      amount: NumberUtils.readDouble(
        json['total'] ?? json['amount'] ?? json['total_amount'],
      ),
      purchaseCount: (json['purchase_count'] as num?)?.toInt() ??
          (json['count'] as num?)?.toInt() ??
          0,
    );
  }

  Map<String, dynamic> toJson() => {
        'supplier_id': supplierId,
        'supplier_name': supplierName,
        'amount': NumberUtils.roundMoney(amount),
        'purchase_count': purchaseCount,
      };

  @override
  List<Object?> get props =>
      [supplierId, supplierName, amount, purchaseCount];
}

class PurchaseSummaryReport extends Equatable {
  const PurchaseSummaryReport({
    this.totalPurchases = 0,
    this.totalPaid = 0,
    this.totalPayable = 0,
    this.purchaseCount = 0,
    this.bySupplier = const [],
    this.from,
    this.to,
  });

  final double totalPurchases;
  final double totalPaid;
  final double totalPayable;
  final int purchaseCount;
  final List<SupplierPurchaseTotal> bySupplier;
  final DateTime? from;
  final DateTime? to;

  PurchaseSummaryReport copyWith({
    double? totalPurchases,
    double? totalPaid,
    double? totalPayable,
    int? purchaseCount,
    List<SupplierPurchaseTotal>? bySupplier,
    DateTime? from,
    DateTime? to,
  }) {
    return PurchaseSummaryReport(
      totalPurchases: totalPurchases ?? this.totalPurchases,
      totalPaid: totalPaid ?? this.totalPaid,
      totalPayable: totalPayable ?? this.totalPayable,
      purchaseCount: purchaseCount ?? this.purchaseCount,
      bySupplier: bySupplier ?? this.bySupplier,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  factory PurchaseSummaryReport.fromJson(Map<String, dynamic> json) {
    final raw = json['by_supplier'] as List<dynamic>? ??
        json['supplier_breakdown'] as List<dynamic>? ??
        const [];
    return PurchaseSummaryReport(
      totalPurchases: NumberUtils.readDouble(
        json['total_purchases'] ?? json['total'],
      ),
      totalPaid: NumberUtils.readDouble(json['paid'] ?? json['total_paid']),
      totalPayable: NumberUtils.readDouble(
        json['payable'] ?? json['total_payable'],
      ),
      purchaseCount: NumberUtils.readInt(
        json['purchase_count'] ?? json['count'],
      ),
      bySupplier: [
        for (final item in raw)
          if (item is Map)
            SupplierPurchaseTotal.fromJson(Map<String, dynamic>.from(item)),
      ],
      from: DateFormatter.parseApi(json['from']),
      to: DateFormatter.parseApi(json['to']),
    );
  }

  Map<String, dynamic> toJson() => {
        'total_purchases': NumberUtils.roundMoney(totalPurchases),
        'total_paid': NumberUtils.roundMoney(totalPaid),
        'total_payable': NumberUtils.roundMoney(totalPayable),
        'purchase_count': purchaseCount,
        'by_supplier': bySupplier.map((e) => e.toJson()).toList(),
        'from': from?.toIso8601String().split('T').first,
        'to': to?.toIso8601String().split('T').first,
      };

  @override
  List<Object?> get props => [
        totalPurchases,
        totalPaid,
        totalPayable,
        purchaseCount,
        bySupplier,
        from,
        to,
      ];
}
