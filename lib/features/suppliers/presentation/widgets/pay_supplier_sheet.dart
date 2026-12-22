import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/party_payment_sheet.dart';
import '../../../payments/domain/models/party_payment_draft.dart';
import '../../../payments/presentation/payment_providers.dart';

class PaySupplierSheet {
  PaySupplierSheet._();

  static Future<bool?> show(
    BuildContext context, {
    required WidgetRef ref,
    required String supplierId,
    required double payableAmount,
  }) {
    return PartyPaymentSheet.show(
      context,
      title: AppStrings.paySupplier,
      balanceLabel: AppStrings.payableAmount,
      maxAmount: payableAmount,
      submitLabel: AppStrings.paySupplier,
      onSubmit: ({
        required amount,
        required mode,
        required paymentDate,
        note,
        required idempotencyKey,
      }) {
        return ref.read(paymentRepositoryProvider).payToSupplier(
              supplierId: supplierId,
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
