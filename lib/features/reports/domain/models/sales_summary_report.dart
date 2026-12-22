import 'package:equatable/equatable.dart';

import '../../../../core/domain/payment_mode.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

class PaymentModeTotal extends Equatable {
  const PaymentModeTotal({
    required this.mode,
    this.amount = 0,
    this.count = 0,
  });

  final PaymentMode mode;
  final double amount;
  final int count;

  factory PaymentModeTotal.fromJson(Map<String, dynamic> json) {
    return PaymentModeTotal(
      mode: PaymentMode.fromJson(
        json['mode'] as String? ??
            json['payment_mode'] as String? ??
            PaymentMode.cash.name,
      ),
      amount: NumberUtils.readDouble(
        json['amount'] ?? json['total_amount'],
      ),
      count: (json['count'] as num?)?.toInt() ??
          (json['sale_count'] as num?)?.toInt() ??
          0,
    );
  }

  Map<String, dynamic> toJson() => {
        'mode': mode.toJson(),
        'amount': NumberUtils.roundMoney(amount),
        'count': count,
      };

  @override
  List<Object?> get props => [mode, amount, count];
}

class SalesSummaryReport extends Equatable {
  const SalesSummaryReport({
    this.totalSales = 0,
    this.totalPaid = 0,
    this.totalDue = 0,
    this.saleCount = 0,
    this.byPaymentMode = const [],
    this.from,
    this.to,
  });

  final double totalSales;
  final double totalPaid;
  final double totalDue;
  final int saleCount;
  final List<PaymentModeTotal> byPaymentMode;
  final DateTime? from;
  final DateTime? to;

  SalesSummaryReport copyWith({
    double? totalSales,
    double? totalPaid,
    double? totalDue,
    int? saleCount,
    List<PaymentModeTotal>? byPaymentMode,
    DateTime? from,
    DateTime? to,
  }) {
    return SalesSummaryReport(
      totalSales: totalSales ?? this.totalSales,
      totalPaid: totalPaid ?? this.totalPaid,
      totalDue: totalDue ?? this.totalDue,
      saleCount: saleCount ?? this.saleCount,
      byPaymentMode: byPaymentMode ?? this.byPaymentMode,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  factory SalesSummaryReport.fromJson(Map<String, dynamic> json) {
    return SalesSummaryReport(
      totalSales: NumberUtils.readDouble(json['total_sales'] ?? json['total']),
      totalPaid: NumberUtils.readDouble(json['paid'] ?? json['total_paid']),
      totalDue: NumberUtils.readDouble(json['due'] ?? json['total_due']),
      saleCount: NumberUtils.readInt(json['sale_count'] ?? json['count']),
      byPaymentMode: _paymentModes(json['by_payment_mode']),
      from: DateFormatter.parseApi(json['from']),
      to: DateFormatter.parseApi(json['to']),
    );
  }

  static List<PaymentModeTotal> _paymentModes(Object? raw) {
    if (raw is Map) {
      return [
        for (final entry in raw.entries)
          if (PaymentMode.values.any((mode) => mode.name == entry.key))
            PaymentModeTotal(
              mode: PaymentMode.fromJson(entry.key.toString()),
              amount: NumberUtils.readDouble(entry.value),
            ),
      ];
    }
    if (raw is List) {
      return [
        for (final item in raw)
          if (item is Map)
            PaymentModeTotal.fromJson(Map<String, dynamic>.from(item)),
      ];
    }
    return const [];
  }

  Map<String, dynamic> toJson() => {
        'total_sales': NumberUtils.roundMoney(totalSales),
        'total_paid': NumberUtils.roundMoney(totalPaid),
        'total_due': NumberUtils.roundMoney(totalDue),
        'sale_count': saleCount,
        'by_payment_mode': byPaymentMode.map((e) => e.toJson()).toList(),
        'from': from?.toIso8601String().split('T').first,
        'to': to?.toIso8601String().split('T').first,
      };

  @override
  List<Object?> get props =>
      [totalSales, totalPaid, totalDue, saleCount, byPaymentMode, from, to];
}
