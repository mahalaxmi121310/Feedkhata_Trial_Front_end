import 'package:dio/dio.dart';

import '../../../core/network/api_envelope.dart';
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

class ApiReportRepository implements ReportRepository {
  ApiReportRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<SalesSummaryReport> salesSummary({DateTime? from, DateTime? to}) async {
    final env = await _dated('/reports/sales-summary', from: from, to: to);
    return SalesSummaryReport.fromJson(env.asMap());
  }

  @override
  Future<PurchaseSummaryReport> purchaseSummary({
    DateTime? from,
    DateTime? to,
  }) async {
    final env = await _dated('/reports/purchase-summary', from: from, to: to);
    return PurchaseSummaryReport.fromJson(env.asMap());
  }

  @override
  Future<ProfitReport> profit({DateTime? from, DateTime? to}) async {
    final env = await _dated('/reports/profit', from: from, to: to);
    return ProfitReport.fromJson(env.asMap());
  }

  @override
  Future<TopProductsReport> topProducts({DateTime? from, DateTime? to}) async {
    final env = await _dated('/reports/top-products', from: from, to: to);
    return TopProductsReport.fromJson(env.asObjectOrItems());
  }

  @override
  Future<TopCustomersReport> topCustomers({DateTime? from, DateTime? to}) async {
    final env = await _dated('/reports/top-customers', from: from, to: to);
    return TopCustomersReport.fromJson(env.asObjectOrItems());
  }

  @override
  Future<DuesReport> dues() async {
    final env = await _api.get('/reports/dues');
    return DuesReport.fromJson(env.asMap());
  }

  @override
  Future<LowStockReport> lowStock() async {
    final env = await _api.get('/reports/low-stock');
    return LowStockReport.fromJson(env.asObjectOrItems());
  }

  @override
  Future<StockValuationReport> stockValuation() async {
    final env = await _api.get('/reports/stock-valuation');
    return StockValuationReport.fromJson(env.asMap());
  }

  @override
  Future<BatchWiseSalesReport> batchWiseSales({
    DateTime? from,
    DateTime? to,
  }) async {
    final env = await _dated('/reports/batch-wise-sales', from: from, to: to);
    return BatchWiseSalesReport.fromJson(env.asObjectOrItems());
  }

  Future<ApiEnvelope> _dated(
    String path, {
    DateTime? from,
    DateTime? to,
  }) {
    return _api.get(path, query: apiQuery({'from': from, 'to': to}));
  }
}
