import '../../../core/domain/paged_result.dart';
import '../../../core/domain/payment_mode.dart';
import 'models/purchase.dart';
import 'models/purchase_draft.dart';

abstract class PurchaseRepository {
  Future<PagedResult<Purchase>> list({
    int page = 1,
    int limit = 20,
    DateTime? from,
    DateTime? to,
    String? supplierId,
    PaymentMode? paymentMode,
  });

  Future<Purchase> create(
    PurchaseDraft draft, {
    required String idempotencyKey,
  });

  Future<Purchase> getById(String purchaseId);

  Future<Purchase> update(
    String purchaseId,
    PurchaseDraft draft,
  );

  Future<void> delete(String purchaseId);
}
