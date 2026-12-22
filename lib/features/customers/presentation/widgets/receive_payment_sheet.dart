import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/party_payment_sheet.dart';
import '../../../payments/domain/models/party_payment_draft.dart';
import '../../../payments/presentation/payment_providers.dart';

class ReceivePaymentSheet {
  ReceivePaymentSheet._();

  static Future<bool?> show(
    BuildContext context, {
    required WidgetRef ref,
    required String customerId,
    required double dueAmount,
  }) {
    return PartyPaymentSheet.show(
      context,
      title: AppStrings.receivePayment,
      balanceLabel: AppStrings.dueAmount,
      maxAmount: dueAmount,
      submitLabel: AppStrings.receivePayment,
      onSubmit: ({
        required amount,
        required mode,
        required paymentDate,
        note,
        required idempotencyKey,
      }) {
        return ref.read(paymentRepositoryProvider).receiveFromCustomer(
              customerId: customerId,
              draft: PartyPaymentDraft(
                amount: amount,
                mode: mode,
                paymentDate: paymentDate,
                note: note,
              ),
              idempotencyKey: idempotencyKey,
            );
      },
    );
  }
}
