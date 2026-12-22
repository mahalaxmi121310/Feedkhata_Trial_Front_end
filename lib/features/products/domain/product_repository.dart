import '../../../core/domain/paged_result.dart';
import '../../../core/domain/product_unit.dart';
import 'models/batch.dart';
import 'models/product.dart';
import 'models/stock_adjustment_draft.dart';
import 'models/stock_history_entry.dart';

abstract class ProductRepository {
  Future<PagedResult<Product>> list({
    String? search,
    int page = 1,
    int limit = 20,
  });

  Future<Product> create({
    required String name,
    String? brand,
    ProductUnit unit = ProductUnit.bag,
    double lowStockLimit = 0,
  });

  Future<Product> getById(String productId);

  Future<Product> update({
    required String productId,
    required String name,
    String? brand,
    ProductUnit unit = ProductUnit.bag,
    double lowStockLimit = 0,
  });

  Future<List<Batch>> batches({
    required String productId,
    bool? active,
  });

  Future<Product> updateStatus({
    required String productId,
    required bool isActive,
  });

  Future<List<StockHistoryEntry>> stockHistory(String productId);

  Future<StockHistoryEntry> createAdjustment(
    StockAdjustmentDraft draft,
  );
}
