import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/payment_mode.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_field.dart';
import '../../../../core/widgets/payment_mode_selector.dart';
import '../purchase_form_controller.dart';

class PurchasePaymentSection extends ConsumerStatefulWidget {
  const PurchasePaymentSection({super.key});

  @override
  ConsumerState<PurchasePaymentSection> createState() =>
      _PurchasePaymentSectionState();
}

class _PurchasePaymentSectionState
    extends ConsumerState<PurchasePaymentSection> {
  late final TextEditingController _paidController;
  bool _paidFocused = false;

  @override
  void initState() {
    super.initState();
    final paid = ref.read(purchaseFormControllerProvider).paidAmount;
    _paidController = TextEditingController(text: _moneyText(paid));
  }

  @override
  void dispose() {
    _paidController.dispose();
    super.dispose();
  }

  String _moneyText(double value) {
    final rounded = NumberUtils.roundMoney(value);
    if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
    return rounded.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(purchaseFormControllerProvider);
    final theme = Theme.of(context);
    final controller = ref.read(purchaseFormControllerProvider.notifier);
    final paidEnabled = state.paymentMode != PaymentMode.credit;

    ref.listen(purchaseFormControllerProvider, (prev, next) {
      if (_paidFocused) return;
      if (prev?.paidAmount == next.paidAmount &&
          prev?.paymentMode == next.paymentMode) {
        return;
      }
      final text = _moneyText(next.paidAmount);
      if (_paidController.text != text) {
        _paidController.text = text;
      }
    });

    final showPayable = state.paymentMode != PaymentMode.credit
        ? state.dueAmount > 1e-9
        : state.totalAmount > 1e-9;
    final payableAmount = state.paymentMode == PaymentMode.credit
        ? state.totalAmount
        : state.dueAmount;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.paymentMode,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          PaymentModeSelector(
            value: state.paymentMode,
            allowedModes: const [
              PaymentMode.cash,
              PaymentMode.upi,
              PaymentMode.credit,
            ],
            onChanged: controller.setPaymentMode,
          ),
          const SizedBox(height: AppSpacing.md),
          Focus(
            onFocusChange: (hasFocus) {
              _paidFocused = hasFocus;
              if (!hasFocus && paidEnabled) {
                final parsed =
                    double.tryParse(_paidController.text.trim()) ?? 0;
                controller.setPaidAmount(parsed);
              }
            },
            child: MoneyField(
              controller: _paidController,
              label: AppStrings.paidAmount,
              enabled: paidEnabled,
              allowZero: true,
              textInputAction: TextInputAction.done,
              onChanged: paidEnabled
                  ? (value) {
                      final parsed = double.tryParse(value.trim());
                      if (parsed == null) return;
                      controller.setPaidAmount(parsed);
                    }
                  : null,
            ),
          ),
          if (showPayable) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.payableOnPurchase(
                CurrencyFormatter.format(payableAmount),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (state.paymentValidationError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              state.paymentValidationError!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
