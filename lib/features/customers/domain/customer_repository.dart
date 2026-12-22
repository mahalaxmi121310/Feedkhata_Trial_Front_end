import '../../../core/domain/ledger_entry.dart';
import '../../../core/domain/paged_result.dart';
import '../../sales/domain/models/sale.dart';
import 'models/customer.dart';

abstract class CustomerRepository {
  Future<PagedResult<Customer>> list({
    String? search,
    bool? hasDue,
    int page = 1,
    int limit = 20,
  });

  Future<Customer> create({
    required String name,
    String? phone,
    String? village,
    String? address,
    String? notes,
  });

  Future<Customer> getById(String customerId);

  Future<Customer> update({
    required String customerId,
    required String name,
    String? phone,
    String? village,
    String? address,
    String? notes,
  });

  Future<void> delete(String customerId);

  Future<List<LedgerEntry>> ledger(String customerId);

  Future<List<Sale>> sales(String customerId);
}
