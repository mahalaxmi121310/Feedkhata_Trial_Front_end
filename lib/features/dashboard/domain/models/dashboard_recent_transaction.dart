import 'package:equatable/equatable.dart';

import '../../../../core/domain/payment_mode.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

class DashboardRecentTransaction extends Equatable {
  const DashboardRecentTransaction({
    required this.id,
    required this.type,
    required this.reference,
    required this.amount,
    required this.date,
    this.partyName,
    this.paymentMode,
  });

  final String id;
  final String type;
  final String reference;
  final double amount;
  final DateTime date;
  final String? partyName;
  final PaymentMode? paymentMode;

  DashboardRecentTransaction copyWith({
    String? id,
    String? type,
    String? reference,
    double? amount,
    DateTime? date,
    String? partyName,
    PaymentMode? paymentMode,
  }) {
    return DashboardRecentTransaction(
      id: id ?? this.id,
      type: type ?? this.type,
      reference: reference ?? this.reference,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      partyName: partyName ?? this.partyName,
      paymentMode: paymentMode ?? this.paymentMode,
    );
  }

  factory DashboardRecentTransaction.fromJson(Map<String, dynamic> json) {
    final modeRaw = json['payment_mode'] as String?;
    final label = json['label'] as String?;
    return DashboardRecentTransaction(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? '',
      reference: json['reference'] as String? ?? label ?? '',
      amount: NumberUtils.readDouble(json['amount']),
      date: DateFormatter.parseApiStrict(json['time'] ?? json['date']),
      partyName: json['party'] as String? ?? json['party_name'] as String?,
      paymentMode: modeRaw == null || modeRaw.isEmpty
          ? null
          : PaymentMode.fromJson(modeRaw),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'reference': reference,
        'amount': NumberUtils.roundMoney(amount),
        'date': date.toIso8601String().split('T').first,
        'party_name': partyName,
        'payment_mode': paymentMode?.toJson(),
      };

  @override
  List<Object?> get props =>
      [id, type, reference, amount, date, partyName, paymentMode];
}
