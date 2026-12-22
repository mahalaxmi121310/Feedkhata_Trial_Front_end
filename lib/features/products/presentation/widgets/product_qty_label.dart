import '../../../../core/domain/product_unit.dart';
import '../../../../core/utils/number_utils.dart';

/// Formats quantity with product unit for display.
String formatProductQty(double qty, ProductUnit unit) {
  final value = NumberUtils.roundQty(qty);
  final label = unit == ProductUnit.kg ? 'kg' : 'bag';
  final text = value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();
  return '$text $label';
}

enum StockLevel { healthy, near, low }

StockLevel stockLevelFor(double totalStock, double lowStockLimit) {
  final stock = NumberUtils.roundQty(totalStock);
  final limit = NumberUtils.roundQty(lowStockLimit);
  if (stock <= limit) return StockLevel.low;
  if (limit > 0 && stock <= NumberUtils.roundQty(limit * 2)) {
    return StockLevel.near;
  }
  return StockLevel.healthy;
}
