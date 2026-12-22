import 'package:dio/dio.dart';

import '../../../core/domain/paged_result.dart';
import '../../../core/domain/payment_mode.dart';
import '../../../core/network/api_envelope.dart';
import '../domain/models/sale.dart';
import '../domain/models/sale_draft.dart';
import '../domain/sale_repository.dart';

class ApiSaleRepository implements SaleRepository {
  ApiSaleRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<PagedResult<Sale>> list({
    int page = 1,
    int limit = 20,
    DateTime? from,
    DateTime? to,
    PaymentMode? paymentMode,
    String? customerId,
  }) async {
    final env = await _api.get(
      '/sales',
      query: apiQuery({
        'page': page,
        'limit': limit,
        'from': from,
        'to': to,
        'payment_mode': paymentMode?.toJson(),
        'customer_id': customerId,
      }),
    );
    final items = env.asList().map(Sale.fromJson).toList();
    return PagedResult(
      items: items,
      page: env.pageOf(page),
      limit: env.limitOf(limit),
      total: env.totalOf(items.length),
      filterTotalAmount: env.totalAmount,
    );
  }

  @override
  Future<Sale> preview(SaleDraft draft) async {
    final env = await _api.post('/sales/preview', data: draft.toJson());
    return Sale.fromJson(env.asMap());
  }

  @override
  Future<Sale> create(
    SaleDraft draft, {
    required String idempotencyKey,
  }) async {
    final env = await _api.post(
      '/sales',
      data: draft.toJson(),
      idempotencyKey: idempotencyKey,
    );
    return Sale.fromJson(env.asMap());
  }

  @override
  Future<Sale> getById(String saleId) async {
    final env = await _api.get('/sales/$saleId');
    return Sale.fromJson(env.asMap());
  }

  @override
  Future<void> voidSale(String saleId) async {
    await _api.delete('/sales/$saleId');
  }
}
