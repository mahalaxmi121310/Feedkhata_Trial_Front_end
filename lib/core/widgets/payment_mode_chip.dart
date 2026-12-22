import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../domain/payment_mode.dart';
import '../theme/app_colors.dart';
import 'pill_chip.dart';
import 'status_badge.dart';

/// Payment mode shown as a coloured `.tag`, or as a selectable pill chip
/// when [onSelected] is given.
class PaymentModeChip extends StatelessWidget {
  const PaymentModeChip({
    super.key,
    required this.mode,
    this.selected = false,
    this.onSelected,
  });

  final PaymentMode mode;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  String get _label => switch (mode) {
        PaymentMode.cash => AppStrings.cash,
        PaymentMode.upi => AppStrings.upi,
        PaymentMode.credit => AppStrings.credit,
      };

  Color get _color => switch (mode) {
        PaymentMode.cash => AppColors.cash,
        PaymentMode.upi => AppColors.upi,
        PaymentMode.credit => AppColors.credit,
      };

  @override
  Widget build(BuildContext context) {
    if (onSelected == null) return TagPill(text: _label, color: _color);
    return PillChip(
      label: _label,
      selected: selected,
      onTap: () => onSelected!(!selected),
    );
  }
}
