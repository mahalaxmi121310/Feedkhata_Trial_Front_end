import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_utils.dart';

class ProfitDailyPoint extends Equatable {
  const ProfitDailyPoint({
    required this.date,
    this.revenue = 0,
    this.cost = 0,
    this.discount = 0,
    this.profit = 0,
  });

  final DateTime date;
  final double revenue;
  final double cost;
  final double discount;
  final double profit;

  factory ProfitDailyPoint.fromJson(Map<String, dynamic> json) {
    return ProfitDailyPoint(
      date: DateFormatter.parseApiStrict(json['date']),
      revenue: NumberUtils.readDouble(json['revenue']),
      cost: NumberUtils.readDouble(json['cost']),
      discount: NumberUtils.readDouble(json['discount']),
      profit: NumberUtils.readDouble(json['profit']),
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String().split('T').first,
        'revenue': NumberUtils.roundMoney(revenue),
        'cost': NumberUtils.roundMoney(cost),
        'discount': NumberUtils.roundMoney(discount),
        'profit': NumberUtils.roundMoney(profit),
      };

  @override
  List<Object?> get props => [date, revenue, cost, discount, profit];
}

class ProfitReport extends Equatable {
  const ProfitReport({
    this.totalProfit = 0,
    this.totalRevenue = 0,
    this.totalCost = 0,
    this.totalDiscount = 0,
    this.daily = const [],
    this.from,
    this.to,
  });

  final double totalProfit;
  final double totalRevenue;
  final double totalCost;
  final double totalDiscount;
  final List<ProfitDailyPoint> daily;
  final DateTime? from;
  final DateTime? to;

  ProfitReport copyWith({
    double? totalProfit,
    double? totalRevenue,
    double? totalCost,
    double? totalDiscount,
    List<ProfitDailyPoint>? daily,
    DateTime? from,
    DateTime? to,
  }) {
    return ProfitReport(
      totalProfit: totalProfit ?? this.totalProfit,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      totalCost: totalCost ?? this.totalCost,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      daily: daily ?? this.daily,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  factory ProfitReport.fromJson(Map<String, dynamic> json) {
    final raw = json['daily'] as List<dynamic>? ??
        json['by_day'] as List<dynamic>? ??
        const [];
    return ProfitReport(
      totalProfit: NumberUtils.readDouble(json['total_profit'] ?? json['profit']),
      totalRevenue: NumberUtils.readDouble(
        json['total_revenue'] ?? json['revenue'],
      ),
      totalCost: NumberUtils.readDouble(json['cost'] ?? json['total_cost']),
      totalDiscount: NumberUtils.readDouble(
        json['discount'] ?? json['total_discount'],
      ),
      daily: [
        for (final item in raw)
          if (item is Map)
            ProfitDailyPoint.fromJson(Map<String, dynamic>.from(item)),
      ],
      from: DateFormatter.parseApi(json['from']),
      to: DateFormatter.parseApi(json['to']),
    );
  }

  Map<String, dynamic> toJson() => {
        'total_profit': NumberUtils.roundMoney(totalProfit),
        'total_revenue': NumberUtils.roundMoney(totalRevenue),
        'total_cost': NumberUtils.roundMoney(totalCost),
        'total_discount': NumberUtils.roundMoney(totalDiscount),
        'daily': daily.map((e) => e.toJson()).toList(),
        'from': from?.toIso8601String().split('T').first,
        'to': to?.toIso8601String().split('T').first,
      };

  @override
  List<Object?> get props => [
        totalProfit,
        totalRevenue,
        totalCost,
        totalDiscount,
        daily,
        from,
        to,
      ];
}
