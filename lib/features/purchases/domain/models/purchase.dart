import 'package:equatable/equatable.dart';

import '../../../../core/domain/payment_mode.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../products/domain/models/batch.dart';
import 'purchase_item.dart';

class Purchase extends Equatable {
  const Purchase({
    required this.id,
    this.invoiceNo,
    this.supplierId,
    this.supplierName,
    this.purchaseDate,
    this.items = const [],
    this.batches = const [],
    this.paymentMode = PaymentMode.cash,
    this.paidAmount = 0,
    this.totalAmount = 0,
    this.dueAmount = 0,
    this.note,
  });

  final String id;
  final String? invoiceNo;
  final String? supplierId;
  final String? supplierName;
  final DateTime? purchaseDate;
  final List<PurchaseItem> items;
  final List<Batch> batches;
  final PaymentMode paymentMode;
  final double paidAmount;
  final double totalAmount;
  final double dueAmount;
  final String? note;

  /// True when no stock from this purchase's batches has been sold.
  bool get canModify {
    if (batches.isEmpty) return false;
    for (final batch in batches) {
      if (NumberUtils.roundQty(batch.qtyRemaining) <
          NumberUtils.roundQty(batch.qtyPurchased) - 1e-9) {
        return false;
      }
    }
    return true;
  }

  Purchase copyWith({
    String? id,
    String? invoiceNo,
    String? supplierId,
    String? supplierName,
    DateTime? purchaseDate,
    List<PurchaseItem>? items,
    List<Batch>? batches,
    PaymentMode? paymentMode,
    double? paidAmount,
    double? totalAmount,
    double? dueAmount,
    String? note,
  }) {
    return Purchase(
      id: id ?? this.id,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      items: items ?? this.items,
      batches: batches ?? this.batches,
      paymentMode: paymentMode ?? this.paymentMode,
      paidAmount: paidAmount ?? this.paidAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      dueAmount: dueAmount ?? this.dueAmount,
      note: note ?? this.note,
    );
  }

  factory Purchase.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final rawBatches = json['batches'] as List<dynamic>? ?? const [];
    return Purchase(
      id: json['id'] as String,
      invoiceNo: json['invoice_no'] as String?,
      supplierId: json['supplier_id'] as String?,
      supplierName: json['supplier_name'] as String?,
      purchaseDate: DateFormatter.parseApi(json['purchase_date']),
      items: [
        for (final item in rawItems)
          if (item is Map)
            PurchaseItem.fromJson(Map<String, dynamic>.from(item)),
      ],
      batches: [
        for (final item in rawBatches)
          if (item is Map) Batch.fromJson(Map<String, dynamic>.from(item)),
      ],
      paymentMode: PaymentMode.fromJson(
        json['payment_mode'] as String? ?? PaymentMode.cash.name,
      ),
      paidAmount: NumberUtils.readDouble(json['paid_amount']),
      totalAmount: NumberUtils.readDouble(json['total_amount']),
      dueAmount: NumberUtils.readDouble(json['due_amount']),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'invoice_no': invoiceNo,
        'supplier_id': supplierId,
        'supplier_name': supplierName,
        'purchase_date': purchaseDate?.toIso8601String().split('T').first,
        'items': items.map((e) => e.toJson()).toList(),
        'batches': batches.map((e) => e.toJson()).toList(),
        'payment_mode': paymentMode.toJson(),
        'paid_amount': NumberUtils.roundMoney(paidAmount),
        'total_amount': NumberUtils.roundMoney(totalAmount),
        'due_amount': NumberUtils.roundMoney(dueAmount),
        'note': note,
      };

  @override
  List<Object?> get props => [
        id,
        invoiceNo,
        supplierId,
        supplierName,
        purchaseDate,
        items,
        batches,
        paymentMode,
        paidAmount,
        totalAmount,
        dueAmount,
        note,
      ];
}
