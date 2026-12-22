import 'package:dio/dio.dart';

import '../../../core/domain/paged_result.dart';
import '../../../core/domain/product_unit.dart';
import '../../../core/network/api_envelope.dart';
import '../../../core/utils/number_utils.dart';
import '../domain/models/batch.dart';
import '../domain/models/product.dart';
import '../domain/models/stock_adjustment_draft.dart';
import '../domain/models/stock_history_entry.dart';
import '../domain/product_repository.dart';

class ApiProductRepository implements ProductRepository {
  ApiProductRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<PagedResult<Product>> list({
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final env = await _api.get(
      '/products',
      query: apiQuery({'search': search, 'page': page, 'limit': limit}),
    );
    final items = env.asList().map(Product.fromJson).toList();
    return PagedResult(
      items: items,
      page: env.pageOf(page),
      limit: env.limitOf(limit),
      total: env.totalOf(items.length),
    );
  }

  @override
  Future<Product> create({
    required String name,
    String? brand,
    ProductUnit unit = ProductUnit.bag,
    double lowStockLimit = 0,
  }) async {
    final env = await _api.post(
      '/products',
      data: _body(
        name: name,
        brand: brand,
        unit: unit,
        lowStockLimit: lowStockLimit,
      ),
    );
    return Product.fromJson(env.asMap());
  }

  @override
  Future<Product> getById(String productId) async {
    final env = await _api.get('/products/$productId');
    return Product.fromJson(env.asMap());
  }

  @override
  Future<Product> update({
    required String productId,
    required String name,
    String? brand,
    ProductUnit unit = ProductUnit.bag,
    double lowStockLimit = 0,
  }) async {
    final env = await _api.put(
      '/products/$productId',
      data: _body(
        name: name,
        brand: brand,
        unit: unit,
        lowStockLimit: lowStockLimit,
      ),
    );
    return Product.fromJson(env.asMap());
  }

  @override
  Future<List<Batch>> batches({
    required String productId,
    bool? active,
  }) async {
    final env = await _api.get(
      '/products/$productId/batches',
      query: apiQuery({'active': active}),
    );
    return env.asList().map(Batch.fromJson).toList();
  }

  @override
  Future<Product> updateStatus({
    required String productId,
    required bool isActive,
  }) async {
    final env = await _api.patch(
      '/products/$productId/status',
      data: {'is_active': isActive},
    );
    return Product.fromJson(env.asMap());
  }

  @override
  Future<List<StockHistoryEntry>> stockHistory(String productId) async {
    final env = await _api.get('/products/$productId/stock-history');
    return env.asList().map(StockHistoryEntry.fromJson).toList();
  }

  @override
  Future<StockHistoryEntry> createAdjustment(StockAdjustmentDraft draft) async {
    final env = await _api.post('/stock-adjustments', data: draft.toJson());
    return StockHistoryEntry.fromJson(env.asMap());
  }

  Map<String, dynamic> _body({
    required String name,
    String? brand,
    required ProductUnit unit,
    required double lowStockLimit,
  }) {
    return {
      'name': name,
      'brand': brand,
      'unit': unit.toJson(),
      'low_stock_limit': NumberUtils.roundQty(lowStockLimit),
    };
  }
}
