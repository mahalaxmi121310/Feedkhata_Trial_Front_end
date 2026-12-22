import 'package:equatable/equatable.dart';

import '../../../../core/domain/payment_mode.dart';
import '../../../../core/utils/number_utils.dart';

class PartyPaymentDraft extends Equatable {
  const PartyPaymentDraft({
    required this.amount,
    required this.mode,
    required this.paymentDate,
    this.note,
  });

  final double amount;
  final PaymentMode mode;
  final DateTime paymentDate;
  final String? note;

  PartyPaymentDraft copyWith({
    double? amount,
    PaymentMode? mode,
    DateTime? paymentDate,
    String? note,
  }) {
    return PartyPaymentDraft(
      amount: amount ?? this.amount,
      mode: mode ?? this.mode,
      paymentDate: paymentDate ?? this.paymentDate,
      note: note ?? this.note,
    );
  }

  factory PartyPaymentDraft.fromJson(Map<String, dynamic> json) {
    return PartyPaymentDraft(
      amount: NumberUtils.readDouble(json['amount']),
      mode: PaymentMode.fromJson(json['mode'] as String),
      paymentDate: DateTime.parse(json['payment_date'] as String),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'amount': NumberUtils.roundMoney(amount),
        'mode': mode.toJson(),
        'payment_date': paymentDate.toIso8601String().split('T').first,
        'note': note,
      };

  @override
  List<Object?> get props => [amount, mode, paymentDate, note];
}
