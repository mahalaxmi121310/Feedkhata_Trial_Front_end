import 'models/batch_wise_sales_report.dart';
import 'models/dues_report.dart';
import 'models/low_stock_report.dart';
import 'models/profit_report.dart';
import 'models/purchase_summary_report.dart';
import 'models/sales_summary_report.dart';
import 'models/stock_valuation_report.dart';
import 'models/top_customers_report.dart';
import 'models/top_products_report.dart';

abstract class ReportRepository {
  Future<SalesSummaryReport> salesSummary({DateTime? from, DateTime? to});

  Future<PurchaseSummaryReport> purchaseSummary({
    DateTime? from,
    DateTime? to,
  });

  Future<ProfitReport> profit({DateTime? from, DateTime? to});

  Future<TopProductsReport> topProducts({DateTime? from, DateTime? to});

  Future<TopCustomersReport> topCustomers({DateTime? from, DateTime? to});

  Future<DuesReport> dues();

  Future<LowStockReport> lowStock();

  Future<StockValuationReport> stockValuation();

  Future<BatchWiseSalesReport> batchWiseSales({
    DateTime? from,
    DateTime? to,
  });
}
