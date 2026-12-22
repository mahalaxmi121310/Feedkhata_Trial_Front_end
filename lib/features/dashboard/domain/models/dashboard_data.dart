import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';
import '../../../products/domain/models/product.dart';
import 'dashboard_recent_transaction.dart';

class DashboardData extends Equatable {
  const DashboardData({
    this.todaySales = 0,
    this.totalDues = 0,
    this.lowStockCount = 0,
    this.cashBalance = 0,
    this.upiBalance = 0,
    this.monthProfit = 0,
    this.stockValue = 0,
    this.recentTransactions = const [],
    this.lowStockProducts = const [],
  });

  final double todaySales;
  final double totalDues;
  final int lowStockCount;
  final double cashBalance;
  final double upiBalance;
  final double monthProfit;
  final double stockValue;
  final List<DashboardRecentTransaction> recentTransactions;
  final List<Product> lowStockProducts;

  DashboardData copyWith({
    double? todaySales,
    double? totalDues,
    int? lowStockCount,
    double? cashBalance,
    double? upiBalance,
    double? monthProfit,
    double? stockValue,
    List<DashboardRecentTransaction>? recentTransactions,
    List<Product>? lowStockProducts,
  }) {
    return DashboardData(
      todaySales: todaySales ?? this.todaySales,
      totalDues: totalDues ?? this.totalDues,
      lowStockCount: lowStockCount ?? this.lowStockCount,
      cashBalance: cashBalance ?? this.cashBalance,
      upiBalance: upiBalance ?? this.upiBalance,
      monthProfit: monthProfit ?? this.monthProfit,
      stockValue: stockValue ?? this.stockValue,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      lowStockProducts: lowStockProducts ?? this.lowStockProducts,
    );
  }

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final rawTx = json['recent_transactions'] as List<dynamic>? ?? const [];
    final rawLow = json['low_stock_products'] as List<dynamic>? ?? const [];
    return DashboardData(
      todaySales: NumberUtils.readDouble(json['today_sales']),
      totalDues: NumberUtils.readDouble(json['total_dues']),
      lowStockCount: (json['low_stock_count'] as num?)?.toInt() ?? 0,
      cashBalance: NumberUtils.readDouble(json['cash_balance']),
      upiBalance: NumberUtils.readDouble(json['upi_balance']),
      monthProfit: NumberUtils.readDouble(json['month_profit']),
      stockValue: NumberUtils.readDouble(json['stock_value']),
      recentTransactions: [
        for (final item in rawTx)
          if (item is Map)
            DashboardRecentTransaction.fromJson(
              Map<String, dynamic>.from(item),
            ),
      ],
      lowStockProducts: [
        for (final item in rawLow)
          if (item is Map) Product.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'today_sales': NumberUtils.roundMoney(todaySales),
        'total_dues': NumberUtils.roundMoney(totalDues),
        'low_stock_count': lowStockCount,
        'cash_balance': NumberUtils.roundMoney(cashBalance),
        'upi_balance': NumberUtils.roundMoney(upiBalance),
        'month_profit': NumberUtils.roundMoney(monthProfit),
        'stock_value': NumberUtils.roundMoney(stockValue),
        'recent_transactions':
            recentTransactions.map((e) => e.toJson()).toList(),
        'low_stock_products': lowStockProducts.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props => [
        todaySales,
        totalDues,
        lowStockCount,
        cashBalance,
        upiBalance,
        monthProfit,
        stockValue,
        recentTransactions,
        lowStockProducts,
      ];
}
