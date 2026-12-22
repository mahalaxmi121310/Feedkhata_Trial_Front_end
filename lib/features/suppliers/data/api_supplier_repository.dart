import 'package:dio/dio.dart';

import '../../../core/domain/ledger_entry.dart';
import '../../../core/domain/paged_result.dart';
import '../../../core/network/api_envelope.dart';
import '../../purchases/domain/models/purchase.dart';
import '../domain/models/supplier.dart';
import '../domain/supplier_repository.dart';

class ApiSupplierRepository implements SupplierRepository {
  ApiSupplierRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<PagedResult<Supplier>> list({
    String? search,
    bool? hasDue,
    int page = 1,
    int limit = 20,
  }) async {
    final env = await _api.get(
      '/suppliers',
      query: apiQuery({
        'search': search,
        'has_due': hasDue,
        'page': page,
        'limit': limit,
      }),
    );
    final items = env.asList().map(Supplier.fromJson).toList();
    return PagedResult(
      items: items,
      page: env.pageOf(page),
      limit: env.limitOf(limit),
      total: env.totalOf(items.length),
      filterTotalAmount: env.totalAmount,
    );
  }

  @override
  Future<Supplier> create({
    required String name,
    String? phone,
    String? village,
    String? address,
    String? notes,
  }) async {
    final env = await _api.post(
      '/suppliers',
      data: _body(
        name: name,
        phone: phone,
        village: village,
        address: address,
        notes: notes,
      ),
    );
    return Supplier.fromJson(env.asMap());
  }

  @override
  Future<Supplier> getById(String supplierId) async {
    final env = await _api.get('/suppliers/$supplierId');
    return Supplier.fromJson(env.asMap());
  }

  @override
  Future<Supplier> update({
    required String supplierId,
    required String name,
    String? phone,
    String? village,
    String? address,
    String? notes,
  }) async {
    final env = await _api.put(
      '/suppliers/$supplierId',
      data: _body(
        name: name,
        phone: phone,
        village: village,
        address: address,
        notes: notes,
      ),
    );
    return Supplier.fromJson(env.asMap());
  }

  @override
  Future<void> delete(String supplierId) async {
    await _api.delete('/suppliers/$supplierId');
  }

  @override
  Future<List<LedgerEntry>> ledger(String supplierId) async {
    final env = await _api.get('/suppliers/$supplierId/ledger');
    return env.asList().map(LedgerEntry.fromJson).toList();
  }

  @override
  Future<List<Purchase>> purchases(String supplierId) async {
    final env = await _api.get('/suppliers/$supplierId/purchases');
    return env.asList().map(Purchase.fromJson).toList();
  }

  Map<String, dynamic> _body({
    required String name,
    String? phone,
    String? village,
    String? address,
    String? notes,
  }) {
    return {
      'name': name,
      'phone': phone,
      'village': village,
      'address': address,
      'notes': notes,
    };
  }
}
