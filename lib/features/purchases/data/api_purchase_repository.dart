import 'package:dio/dio.dart';

import '../../../core/domain/paged_result.dart';
import '../../../core/domain/payment_mode.dart';
import '../../../core/network/api_envelope.dart';
import '../domain/models/purchase.dart';
import '../domain/models/purchase_draft.dart';
import '../domain/purchase_repository.dart';

class ApiPurchaseRepository implements PurchaseRepository {
  ApiPurchaseRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<PagedResult<Purchase>> list({
    int page = 1,
    int limit = 20,
    DateTime? from,
    DateTime? to,
    String? supplierId,
    PaymentMode? paymentMode,
  }) async {
    final env = await _api.get(
      '/purchases',
      query: apiQuery({
        'page': page,
        'limit': limit,
        'from': from,
        'to': to,
        'supplier_id': supplierId,
        'payment_mode': paymentMode?.toJson(),
      }),
    );
    final items = env.asList().map(Purchase.fromJson).toList();
    return PagedResult(
      items: items,
      page: env.pageOf(page),
      limit: env.limitOf(limit),
      total: env.totalOf(items.length),
      filterTotalAmount: env.totalAmount,
    );
  }

  @override
  Future<Purchase> create(
    PurchaseDraft draft, {
    required String idempotencyKey,
  }) async {
    final env = await _api.post(
      '/purchases',
      data: draft.toJson(),
      idempotencyKey: idempotencyKey,
    );
    return Purchase.fromJson(env.asMap());
  }

  @override
  Future<Purchase> getById(String purchaseId) async {
    final env = await _api.get('/purchases/$purchaseId');
    return Purchase.fromJson(env.asMap());
  }

  @override
  Future<Purchase> update(String purchaseId, PurchaseDraft draft) async {
    final env = await _api.put('/purchases/$purchaseId', data: draft.toJson());
    return Purchase.fromJson(env.asMap());
  }

  @override
  Future<void> delete(String purchaseId) async {
    await _api.delete('/purchases/$purchaseId');
  }
}
