import 'models/party_payment.dart';
import 'models/party_payment_draft.dart';

abstract class PaymentRepository {
  Future<PartyPayment> receiveFromCustomer({
    required String customerId,
    required PartyPaymentDraft draft,
    required String idempotencyKey,
  });

  Future<PartyPayment> payToSupplier({
    required String supplierId,
    required PartyPaymentDraft draft,
    required String idempotencyKey,
  });
}
