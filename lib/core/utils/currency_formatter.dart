import 'package:intl/intl.dart';

/// Indian rupee formatting with Indian digit grouping (e.g. ₹1,25,000).
/// Whole amounts drop the ".00"; amounts with paise keep two decimals.
abstract final class CurrencyFormatter {
  static final NumberFormat _whole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _paise = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Rounds to 2 decimal places then formats.
  static String format(num amount) {
    final rounded = (amount * 100).roundToDouble() / 100;
    final isWhole = rounded == rounded.roundToDouble();
    return (isWhole ? _whole : _paise).format(rounded);
  }

  /// Compact form without symbol (for inputs).
  static String formatPlain(num amount) {
    final rounded = (amount * 100).roundToDouble() / 100;
    return NumberFormat('#,##,##0.00', 'en_IN').format(rounded);
  }
}
