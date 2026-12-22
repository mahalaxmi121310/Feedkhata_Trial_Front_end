/// Money and quantity helpers. Money → 2 decimals, qty → 3 decimals.
abstract final class NumberUtils {
  static double roundMoney(double value) =>
      (value * 100).roundToDouble() / 100;

  static double roundQty(double value) =>
      (value * 1000).roundToDouble() / 1000;

  /// Accepts JSON `number | string` (API allows both).
  static double readDouble(Object? value, [double fallback = 0]) {
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  static double? readDoubleOrNull(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static int readInt(Object? value, [int fallback = 0]) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? fallback;
  }
}
