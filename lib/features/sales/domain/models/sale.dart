import 'package:equatable/equatable.dart';

import '../../../../core/domain/payment_mode.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';
import 'sale_item.dart';

class Sale extends Equatable {
  const Sale({
    required this.id,
    required this.invoiceNo,
    this.customerId,
    this.customerName,
    this.saleDate,
    this.items = const [],
    required this.subtotal,
    this.discount = 0,
    required this.totalAmount,
    required this.paymentMode,
    required this.paidAmount,
    required this.dueAmount,
    required this.profit,
    this.note,
    this.isVoided = false,
  });

  final String id;
  final String invoiceNo;
  final String? customerId;
  final String? customerName;
  final DateTime? saleDate;
  final List<SaleItem> items;
  final double subtotal;
  final double discount;
  final double totalAmount;
  final PaymentMode paymentMode;
  final double paidAmount;
  final double dueAmount;
  final double profit;
  final String? note;
  final bool isVoided;

  Sale copyWith({
    String? id,
    String? invoiceNo,
    String? customerId,
    String? customerName,
    DateTime? saleDate,
    List<SaleItem>? items,
    double? subtotal,
    double? discount,
    double? totalAmount,
    PaymentMode? paymentMode,
    double? paidAmount,
    double? dueAmount,
    double? profit,
    String? note,
    bool? isVoided,
  }) {
    return Sale(
      id: id ?? this.id,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      saleDate: saleDate ?? this.saleDate,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMode: paymentMode ?? this.paymentMode,
      paidAmount: paidAmount ?? this.paidAmount,
      dueAmount: dueAmount ?? this.dueAmount,
      profit: profit ?? this.profit,
      note: note ?? this.note,
      isVoided: isVoided ?? this.isVoided,
    );
  }

  factory Sale.fromJson(Map<String, dynamic> json) {
    final customerRaw = json['customer'];
    final customer = customerRaw is Map
        ? Map<String, dynamic>.from(customerRaw)
        : null;
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final status = json['status'] as String?;
    return Sale(
      id: json['id'] as String? ?? '',
      invoiceNo: json['invoice_no'] as String? ?? '',
      customerId: customer?['id'] as String? ?? json['customer_id'] as String?,
      customerName:
          customer?['name'] as String? ?? json['customer_name'] as String?,
      saleDate: DateFormatter.parseApi(json['sale_date']),
      items: [
        for (final item in rawItems)
          if (item is Map) SaleItem.fromJson(Map<String, dynamic>.from(item)),
      ],
      subtotal: NumberUtils.readDouble(json['subtotal']),
      discount: NumberUtils.readDouble(json['discount']),
      totalAmount: NumberUtils.readDouble(json['total_amount']),
      paymentMode: PaymentMode.fromJson(
        json['payment_mode'] as String? ?? PaymentMode.cash.name,
      ),
      paidAmount: NumberUtils.readDouble(json['paid_amount']),
      dueAmount: NumberUtils.readDouble(json['due_amount']),
      profit: NumberUtils.readDouble(json['profit']),
      note: json['note'] as String?,
      isVoided: json['is_voided'] as bool? ??
          json['voided'] as bool? ??
          status == 'voided',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'invoice_no': invoiceNo,
        'customer': customerId == null
            ? null
            : {'id': customerId, 'name': customerName},
        'sale_date': saleDate?.toIso8601String().split('T').first,
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': NumberUtils.roundMoney(subtotal),
        'discount': NumberUtils.roundMoney(discount),
        'total_amount': NumberUtils.roundMoney(totalAmount),
        'payment_mode': paymentMode.toJson(),
        'paid_amount': NumberUtils.roundMoney(paidAmount),
        'due_amount': NumberUtils.roundMoney(dueAmount),
        'profit': NumberUtils.roundMoney(profit),
        'note': note,
        'is_voided': isVoided,
      };

  @override
  List<Object?> get props => [
        id,
        invoiceNo,
        customerId,
        customerName,
        saleDate,
        items,
        subtotal,
        discount,
        totalAmount,
        paymentMode,
        paidAmount,
        dueAmount,
        profit,
        note,
        isVoided,
      ];
}
