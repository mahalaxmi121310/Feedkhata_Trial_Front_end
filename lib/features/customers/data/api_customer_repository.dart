import 'package:dio/dio.dart';

import '../../../core/domain/ledger_entry.dart';
import '../../../core/domain/paged_result.dart';
import '../../../core/network/api_envelope.dart';
import '../../sales/domain/models/sale.dart';
import '../domain/customer_repository.dart';
import '../domain/models/customer.dart';

class ApiCustomerRepository implements CustomerRepository {
  ApiCustomerRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<PagedResult<Customer>> list({
    String? search,
    bool? hasDue,
    int page = 1,
    int limit = 20,
  }) async {
    final env = await _api.get(
      '/customers',
      query: apiQuery({
        'search': search,
        'has_due': hasDue,
        'page': page,
        'limit': limit,
      }),
    );
    return _page(env, Customer.fromJson, page: page, limit: limit);
  }

  @override
  Future<Customer> create({
    required String name,
    String? phone,
    String? village,
    String? address,
    String? notes,
  }) async {
    final env = await _api.post(
      '/customers',
      data: _body(
        name: name,
        phone: phone,
        village: village,
        address: address,
        notes: notes,
      ),
    );
    return Customer.fromJson(env.asMap());
  }

  @override
  Future<Customer> getById(String customerId) async {
    final env = await _api.get('/customers/$customerId');
    return Customer.fromJson(env.asMap());
  }

  @override
  Future<Customer> update({
    required String customerId,
    required String name,
    String? phone,
    String? village,
    String? address,
    String? notes,
  }) async {
    final env = await _api.put(
      '/customers/$customerId',
      data: _body(
        name: name,
        phone: phone,
        village: village,
        address: address,
        notes: notes,
      ),
    );
    return Customer.fromJson(env.asMap());
  }

  @override
  Future<void> delete(String customerId) async {
    await _api.delete('/customers/$customerId');
  }

  @override
  Future<List<LedgerEntry>> ledger(String customerId) async {
    final env = await _api.get('/customers/$customerId/ledger');
    return env.asList().map(LedgerEntry.fromJson).toList();
  }

  @override
  Future<List<Sale>> sales(String customerId) async {
    final env = await _api.get('/customers/$customerId/sales');
    return env.asList().map(Sale.fromJson).toList();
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

PagedResult<T> _page<T>(
  ApiEnvelope env,
  T Function(Map<String, dynamic>) parse, {
  required int page,
  required int limit,
}) {
  final items = env.asList().map(parse).toList();
  return PagedResult(
    items: items,
    page: env.pageOf(page),
    limit: env.limitOf(limit),
    total: env.totalOf(items.length),
    filterTotalAmount: env.totalAmount,
  );
}
