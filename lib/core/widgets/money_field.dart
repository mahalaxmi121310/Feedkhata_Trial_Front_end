import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../utils/input_formatters.dart';
import '../utils/validators.dart';
import 'app_text_field.dart';

class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    this.controller,
    this.label,
    this.helperText,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.textInputAction = TextInputAction.next,
    this.allowZero = true,
  });

  final TextEditingController? controller;
  final String? label;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final TextInputAction textInputAction;

  /// When true uses [Validators.money] (>= 0); otherwise [Validators.positiveMoney].
  final bool allowZero;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      label: label,
      helperText: helperText,
      prefixText: '${AppStrings.rupeePrefix} ',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: textInputAction,
      inputFormatters: [DecimalTextInputFormatter(maxDecimals: 2)],
      validator: validator ?? (allowZero ? Validators.money : Validators.positiveMoney),
      onChanged: onChanged,
      enabled: enabled,
    );
  }
}
