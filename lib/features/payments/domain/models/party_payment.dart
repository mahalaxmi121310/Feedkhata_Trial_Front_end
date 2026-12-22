import 'package:equatable/equatable.dart';

import '../../../../core/domain/payment_mode.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

class PartyPayment extends Equatable {
  const PartyPayment({
    required this.id,
    required this.amount,
    required this.mode,
    this.paymentDate,
    this.note,
    this.customerDue,
    this.supplierPayable,
  });

  final String id;
  final double amount;
  final PaymentMode mode;
  final DateTime? paymentDate;
  final String? note;
  final double? customerDue;
  final double? supplierPayable;

  PartyPayment copyWith({
    String? id,
    double? amount,
    PaymentMode? mode,
    DateTime? paymentDate,
    String? note,
    double? customerDue,
    double? supplierPayable,
  }) {
    return PartyPayment(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      mode: mode ?? this.mode,
      paymentDate: paymentDate ?? this.paymentDate,
      note: note ?? this.note,
      customerDue: customerDue ?? this.customerDue,
      supplierPayable: supplierPayable ?? this.supplierPayable,
    );
  }

  factory PartyPayment.fromJson(Map<String, dynamic> json) {
    return PartyPayment(
      id: json['id'] as String,
      amount: NumberUtils.readDouble(json['amount']),
      mode: PaymentMode.fromJson(json['mode'] as String),
      paymentDate: DateFormatter.parseApi(json['payment_date']),
      note: json['note'] as String?,
      customerDue: NumberUtils.readDoubleOrNull(
        json['customer_due'] ?? json['due_amount'],
      ),
      supplierPayable: NumberUtils.readDoubleOrNull(json['supplier_payable']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': NumberUtils.roundMoney(amount),
        'mode': mode.toJson(),
        'payment_date': paymentDate?.toIso8601String().split('T').first,
        'note': note,
        'customer_due':
            customerDue == null ? null : NumberUtils.roundMoney(customerDue!),
        'supplier_payable': supplierPayable == null
            ? null
            : NumberUtils.roundMoney(supplierPayable!),
      };

  @override
  List<Object?> get props => [
        id,
        amount,
        mode,
        paymentDate,
        note,
        customerDue,
        supplierPayable,
      ];
}
