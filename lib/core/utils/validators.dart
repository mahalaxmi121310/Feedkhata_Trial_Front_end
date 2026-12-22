import '../constants/app_strings.dart';
import 'currency_formatter.dart';
import 'number_utils.dart';

/// Form field validators. All return `null` when valid, else a message.
abstract final class Validators {
  static String? requiredText(String label, String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.fieldRequired(label);
    }
    return null;
  }

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || trimmed.length > 160) {
      return AppStrings.invalidName;
    }
    return null;
  }

  /// Empty is allowed; otherwise exactly 10 digits starting with 6–9.
  static String? phoneOptional(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(trimmed)) {
      return AppStrings.invalidPhone;
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return AppStrings.invalidEmail;
    final ok = RegExp(
      r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(trimmed);
    if (!ok) return AppStrings.invalidEmail;
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length < 6) {
      return AppStrings.invalidPassword;
    }
    return null;
  }

  static String? quantity(String? value) {
    final parsed = _parseDecimal(value);
    if (parsed == null || parsed <= 0) return AppStrings.invalidQuantity;
    if (!_hasAtMostDecimals(value!, 3)) {
      return AppStrings.invalidQuantityDecimals;
    }
    return null;
  }

  static String? money(String? value) {
    final parsed = _parseDecimal(value);
    if (parsed == null || parsed < 0) return AppStrings.invalidMoney;
    if (!_hasAtMostDecimals(value!, 2)) {
      return AppStrings.invalidMoneyDecimals;
    }
    return null;
  }

  static String? positiveMoney(String? value) {
    final parsed = _parseDecimal(value);
    if (parsed == null || parsed <= 0) return AppStrings.invalidPositiveMoney;
    if (!_hasAtMostDecimals(value!, 2)) {
      return AppStrings.invalidMoneyDecimals;
    }
    return null;
  }

  /// Paid amount in range `0..total` (inclusive).
  static String? Function(String?) paidAmount(num total) {
    final max = NumberUtils.roundMoney(total.toDouble());
    return (value) {
      final parsed = _parseDecimal(value);
      if (parsed == null || parsed < 0 || parsed > max) {
        return AppStrings.invalidPaidAmount(CurrencyFormatter.format(max));
      }
      if (!_hasAtMostDecimals(value!, 2)) {
        return AppStrings.invalidMoneyDecimals;
      }
      return null;
    };
  }

  /// Party payment: `> 0` and `<= maxDue`.
  static String? Function(String?) paymentAmount(num maxDue) {
    final max = NumberUtils.roundMoney(maxDue.toDouble());
    return (value) {
      final parsed = _parseDecimal(value);
      if (parsed == null || parsed <= 0 || parsed > max) {
        return AppStrings.invalidPaymentAmount(CurrencyFormatter.format(max));
      }
      if (!_hasAtMostDecimals(value!, 2)) {
        return AppStrings.invalidMoneyDecimals;
      }
      return null;
    };
  }

  /// Discount in range `0..subtotal` (inclusive).
  static String? Function(String?) discount(num subtotal) {
    final max = NumberUtils.roundMoney(subtotal.toDouble());
    return (value) {
      final parsed = _parseDecimal(value);
      if (parsed == null || parsed < 0 || parsed > max) {
        return AppStrings.invalidDiscount(CurrencyFormatter.format(max));
      }
      if (!_hasAtMostDecimals(value!, 2)) {
        return AppStrings.invalidMoneyDecimals;
      }
      return null;
    };
  }

  static String? reason(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || trimmed.length > 255) {
      return AppStrings.invalidReason;
    }
    return null;
  }

  /// Low stock limit: `>= 0`, at most 3 decimal places.
  static String? nonNegativeQty(String? value) {
    final parsed = _parseDecimal(value);
    if (parsed == null || parsed < 0) return AppStrings.invalidLowStockLimit;
    if (!_hasAtMostDecimals(value!, 3)) {
      return AppStrings.invalidQuantityDecimals;
    }
    return null;
  }

  /// Stock adjustment qty: non-zero, at most 3 decimal places.
  static String? qtyChange(String? value) {
    final parsed = _parseDecimal(value);
    if (parsed == null || parsed == 0) return AppStrings.invalidQtyChange;
    if (!_hasAtMostDecimals(value!, 3)) {
      return AppStrings.invalidQuantityDecimals;
    }
    return null;
  }

  static double? _parseDecimal(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }

  static bool _hasAtMostDecimals(String value, int maxDecimals) {
    final trimmed = value.trim();
    final dot = trimmed.indexOf('.');
    if (dot < 0) return true;
    return trimmed.length - dot - 1 <= maxDecimals;
  }
}
