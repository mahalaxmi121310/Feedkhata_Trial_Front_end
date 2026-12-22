import '../../../core/domain/paged_result.dart';
import '../../../core/domain/payment_mode.dart';
import 'models/sale.dart';
import 'models/sale_draft.dart';

abstract class SaleRepository {
  Future<PagedResult<Sale>> list({
    int page = 1,
    int limit = 20,
    DateTime? from,
    DateTime? to,
    PaymentMode? paymentMode,
    String? customerId,
  });

  Future<Sale> preview(SaleDraft draft);

  Future<Sale> create(
    SaleDraft draft, {
    required String idempotencyKey,
  });

  Future<Sale> getById(String saleId);

  Future<void> voidSale(String saleId);
}
