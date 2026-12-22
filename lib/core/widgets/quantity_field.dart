import 'package:flutter/material.dart';

import '../utils/input_formatters.dart';
import '../utils/validators.dart';
import 'app_text_field.dart';

class QuantityField extends StatelessWidget {
  const QuantityField({
    super.key,
    this.controller,
    this.label,
    this.helperText,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.textInputAction = TextInputAction.next,
    this.prefixIcon,
  });

  final TextEditingController? controller;
  final String? label;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final TextInputAction textInputAction;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      label: label,
      helperText: helperText,
      prefixIcon: prefixIcon,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: textInputAction,
      inputFormatters: [DecimalTextInputFormatter(maxDecimals: 3)],
      validator: validator ?? Validators.quantity,
      onChanged: onChanged,
      enabled: enabled,
    );
  }
}
