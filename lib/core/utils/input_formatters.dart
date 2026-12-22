import 'package:flutter/services.dart';

/// Allows digits with an optional decimal point and at most [maxDecimals].
class DecimalTextInputFormatter extends TextInputFormatter {
  DecimalTextInputFormatter({this.maxDecimals = 2});

  final int maxDecimals;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;

    if (text == '.') {
      return const TextEditingValue(
        text: '0.',
        selection: TextSelection.collapsed(offset: 2),
      );
    }

    final pattern = maxDecimals <= 0
        ? RegExp(r'^\d+$')
        : RegExp('^\\d+(\\.\\d{0,$maxDecimals})?\$');

    if (!pattern.hasMatch(text)) return oldValue;
    return newValue;
  }
}

/// Like [DecimalTextInputFormatter] but allows an optional leading minus.
class SignedDecimalTextInputFormatter extends TextInputFormatter {
  SignedDecimalTextInputFormatter({this.maxDecimals = 3});

  final int maxDecimals;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty || text == '-') return newValue;

    if (text == '.' || text == '-.') {
      final normalized = text.startsWith('-') ? '-0.' : '0.';
      return TextEditingValue(
        text: normalized,
        selection: TextSelection.collapsed(offset: normalized.length),
      );
    }

    final pattern = maxDecimals <= 0
        ? RegExp(r'^-?\d+$')
        : RegExp('^-?\\d+(\\.\\d{0,$maxDecimals})?\$');

    if (!pattern.hasMatch(text)) return oldValue;
    return newValue;
  }
}

/// Digits only, capped at [maxLength] (default 10 for Indian mobile).
class PhoneDigitsInputFormatter extends TextInputFormatter {
  PhoneDigitsInputFormatter({this.maxLength = 10});

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clipped =
        digits.length > maxLength ? digits.substring(0, maxLength) : digits;
    return TextEditingValue(
      text: clipped,
      selection: TextSelection.collapsed(offset: clipped.length),
    );
  }
}
