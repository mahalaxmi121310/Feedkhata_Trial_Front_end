import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../domain/payment_mode.dart';
import 'pill_tabs.dart';

/// Payment-mode pill tabs (prototype Cash / UPI / Credit `.tabs`). Pass
/// [allowedModes] to restrict options (e.g. cash + UPI for party payments).
class PaymentModeSelector extends StatelessWidget {
  const PaymentModeSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.allowedModes = const [
      PaymentMode.cash,
      PaymentMode.upi,
      PaymentMode.credit,
    ],
  });

  final PaymentMode value;
  final ValueChanged<PaymentMode> onChanged;
  final List<PaymentMode> allowedModes;

  static String labelOf(PaymentMode mode) => switch (mode) {
        PaymentMode.cash => AppStrings.cash,
        PaymentMode.upi => AppStrings.upi,
        PaymentMode.credit => AppStrings.credit,
      };

  @override
  Widget build(BuildContext context) {
    return PillTabs<PaymentMode>(
      values: allowedModes,
      labelOf: labelOf,
      selected: value,
      onChanged: onChanged,
    );
  }
}
