import 'package:equatable/equatable.dart';

import '../../../../core/domain/payment_mode.dart';
import '../../../../core/utils/number_utils.dart';
import 'purchase_item.dart';

class PurchaseDraft extends Equatable {
  const PurchaseDraft({
    required this.supplierId,
    required this.purchaseDate,
    required this.items,
    this.paymentMode = PaymentMode.cash,
    this.paidAmount = 0,
    this.note,
  });

  final String supplierId;
  final DateTime purchaseDate;
  final List<PurchaseItem> items;
  final PaymentMode paymentMode;
  final double paidAmount;
  final String? note;

  PurchaseDraft copyWith({
    String? supplierId,
    DateTime? purchaseDate,
    List<PurchaseItem>? items,
    PaymentMode? paymentMode,
    double? paidAmount,
    String? note,
  }) {
    return PurchaseDraft(
      supplierId: supplierId ?? this.supplierId,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      items: items ?? this.items,
      paymentMode: paymentMode ?? this.paymentMode,
      paidAmount: paidAmount ?? this.paidAmount,
      note: note ?? this.note,
    );
  }

  factory PurchaseDraft.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return PurchaseDraft(
      supplierId: json['supplier_id'] as String,
      purchaseDate: DateTime.parse(json['purchase_date'] as String),
      items: rawItems
          .map((e) => PurchaseItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      paymentMode: PaymentMode.fromJson(
        json['payment_mode'] as String? ?? PaymentMode.cash.name,
      ),
      paidAmount: NumberUtils.readDouble(json['paid_amount']),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'supplier_id': supplierId,
        'purchase_date': purchaseDate.toIso8601String().split('T').first,
        'items': items.map((e) => e.toInputJson()).toList(),
        'payment_mode': paymentMode.toJson(),
        'paid_amount': NumberUtils.roundMoney(paidAmount),
        'note': note,
      };

  @override
  List<Object?> get props =>
      [supplierId, purchaseDate, items, paymentMode, paidAmount, note];
}
