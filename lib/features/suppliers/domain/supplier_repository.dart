import '../../../core/domain/ledger_entry.dart';
import '../../../core/domain/paged_result.dart';
import '../../purchases/domain/models/purchase.dart';
import 'models/supplier.dart';

abstract class SupplierRepository {
  Future<PagedResult<Supplier>> list({
    String? search,
    bool? hasDue,
    int page = 1,
    int limit = 20,
  });

  Future<Supplier> create({
    required String name,
    String? phone,
    String? village,
    String? address,
    String? notes,
  });

  Future<Supplier> getById(String supplierId);

  Future<Supplier> update({
    required String supplierId,
    required String name,
    String? phone,
    String? village,
    String? address,
    String? notes,
  });

  Future<void> delete(String supplierId);

  Future<List<LedgerEntry>> ledger(String supplierId);

  Future<List<Purchase>> purchases(String supplierId);
}
