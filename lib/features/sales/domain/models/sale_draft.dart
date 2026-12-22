import 'package:equatable/equatable.dart';

import '../../../../core/domain/payment_mode.dart';
import '../../../../core/utils/number_utils.dart';
import 'sale_item_draft.dart';

class SaleDraft extends Equatable {
  const SaleDraft({
    this.customerId,
    required this.saleDate,
    required this.items,
    this.discount = 0,
    required this.paymentMode,
    required this.paidAmount,
    this.note,
  });

  final String? customerId;
  final DateTime saleDate;
  final List<SaleItemDraft> items;
  final double discount;
  final PaymentMode paymentMode;
  final double paidAmount;
  final String? note;

  SaleDraft copyWith({
    String? customerId,
    bool clearCustomerId = false,
    DateTime? saleDate,
    List<SaleItemDraft>? items,
    double? discount,
    PaymentMode? paymentMode,
    double? paidAmount,
    String? note,
  }) {
    return SaleDraft(
      customerId: clearCustomerId ? null : (customerId ?? this.customerId),
      saleDate: saleDate ?? this.saleDate,
      items: items ?? this.items,
      discount: discount ?? this.discount,
      paymentMode: paymentMode ?? this.paymentMode,
      paidAmount: paidAmount ?? this.paidAmount,
      note: note ?? this.note,
    );
  }

  factory SaleDraft.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return SaleDraft(
      customerId: json['customer_id'] as String?,
      saleDate: DateTime.parse(json['sale_date'] as String),
      items: rawItems
          .map((e) => SaleItemDraft.fromJson(e as Map<String, dynamic>))
          .toList(),
      discount: NumberUtils.readDouble(json['discount']),
      paymentMode: PaymentMode.fromJson(json['payment_mode'] as String),
      paidAmount: NumberUtils.readDouble(json['paid_amount']),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'customer_id': customerId,
        'sale_date': saleDate.toIso8601String().split('T').first,
        'items': items.map((e) => e.toJson()).toList(),
        'discount': NumberUtils.roundMoney(discount),
        'payment_mode': paymentMode.toJson(),
        'paid_amount': NumberUtils.roundMoney(paidAmount),
        'note': note,
      };

  @override
  List<Object?> get props =>
      [customerId, saleDate, items, discount, paymentMode, paidAmount, note];
}
