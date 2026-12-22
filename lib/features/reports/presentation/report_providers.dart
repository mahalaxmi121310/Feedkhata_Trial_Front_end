import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../data/api_report_repository.dart';
import '../domain/models/batch_wise_sales_report.dart';
import '../domain/models/dues_report.dart';
import '../domain/models/low_stock_report.dart';
import '../domain/models/profit_report.dart';
import '../domain/models/purchase_summary_report.dart';
import '../domain/models/sales_summary_report.dart';
import '../domain/models/stock_valuation_report.dart';
import '../domain/models/top_customers_report.dart';
import '../domain/models/top_products_report.dart';
import '../domain/report_repository.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ApiReportRepository(ref.watch(dioProvider));
});

typedef ReportDateKey = ({DateTime? from, DateTime? to});

DateTime reportDateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

enum ReportDatePreset { today, last7Days, thisMonth, custom }

({DateTime from, DateTime to}) reportDateRangeForPreset(
  ReportDatePreset preset,
) {
  final now = reportDateOnly(DateTime.now());
  switch (preset) {
    case ReportDatePreset.today:
      return (from: now, to: now);
    case ReportDatePreset.last7Days:
      return (from: now.subtract(const Duration(days: 6)), to: now);
    case ReportDatePreset.thisMonth:
      return (from: DateTime(now.year, now.month, 1), to: now);
    case ReportDatePreset.custom:
      return (from: now, to: now);
  }
}

final salesSummaryProvider = FutureProvider.autoDispose
    .family<SalesSummaryReport, ReportDateKey>((ref, range) {
  return ref.watch(reportRepositoryProvider).salesSummary(
        from: range.from,
        to: range.to,
      );
});

final purchaseSummaryProvider = FutureProvider.autoDispose
    .family<PurchaseSummaryReport, ReportDateKey>((ref, range) {
  return ref.watch(reportRepositoryProvider).purchaseSummary(
        from: range.from,
        to: range.to,
      );
});

final profitReportProvider =
    FutureProvider.autoDispose.family<ProfitReport, ReportDateKey>((ref, range) {
  return ref.watch(reportRepositoryProvider).profit(
        from: range.from,
        to: range.to,
      );
});

final topProductsProvider = FutureProvider.autoDispose
    .family<TopProductsReport, ReportDateKey>((ref, range) {
  return ref.watch(reportRepositoryProvider).topProducts(
        from: range.from,
        to: range.to,
      );
});

final topCustomersProvider = FutureProvider.autoDispose
    .family<TopCustomersReport, ReportDateKey>((ref, range) {
  return ref.watch(reportRepositoryProvider).topCustomers(
        from: range.from,
        to: range.to,
      );
});

final duesReportProvider = FutureProvider.autoDispose<DuesReport>((ref) {
  return ref.watch(reportRepositoryProvider).dues();
});

final lowStockReportProvider =
    FutureProvider.autoDispose<LowStockReport>((ref) {
  return ref.watch(reportRepositoryProvider).lowStock();
});

final stockValuationProvider =
    FutureProvider.autoDispose<StockValuationReport>((ref) {
  return ref.watch(reportRepositoryProvider).stockValuation();
});

final batchWiseSalesProvider = FutureProvider.autoDispose
    .family<BatchWiseSalesReport, ReportDateKey>((ref, range) {
  return ref.watch(reportRepositoryProvider).batchWiseSales(
        from: range.from,
        to: range.to,
      );
});

/// Clears cached report providers after stock/money mutations.
void invalidateReportProviders(WidgetRef ref) {
  ref.invalidate(salesSummaryProvider);
  ref.invalidate(purchaseSummaryProvider);
  ref.invalidate(profitReportProvider);
  ref.invalidate(topProductsProvider);
  ref.invalidate(topCustomersProvider);
  ref.invalidate(duesReportProvider);
  ref.invalidate(lowStockReportProvider);
  ref.invalidate(stockValuationProvider);
  ref.invalidate(batchWiseSalesProvider);
}
