import 'package:dio/dio.dart';

import '../../../core/network/api_envelope.dart';
import '../domain/models/party_payment.dart';
import '../domain/models/party_payment_draft.dart';
import '../domain/payment_repository.dart';

class ApiPaymentRepository implements PaymentRepository {
  ApiPaymentRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<PartyPayment> receiveFromCustomer({
    required String customerId,
    required PartyPaymentDraft draft,
    required String idempotencyKey,
  }) async {
    final env = await _api.post(
      '/customers/$customerId/payments',
      data: draft.toJson(),
      idempotencyKey: idempotencyKey,
    );
    return PartyPayment.fromJson(env.asMap());
  }

  @override
  Future<PartyPayment> payToSupplier({
    required String supplierId,
    required PartyPaymentDraft draft,
    required String idempotencyKey,
  }) async {
    final env = await _api.post(
      '/suppliers/$supplierId/payments',
      data: draft.toJson(),
      idempotencyKey: idempotencyKey,
    );
    return PartyPayment.fromJson(env.asMap());
  }
}
