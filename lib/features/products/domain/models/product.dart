import 'package:equatable/equatable.dart';

import '../../../../core/domain/product_unit.dart';
import '../../../../core/utils/number_utils.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    this.brand,
    this.unit = ProductUnit.bag,
    this.lowStockLimit = 0,
    this.isActive = true,
    this.totalStock = 0,
    this.currentSellingPrice,
    this.nextPrice,
    this.nextPriceAfterQty,
    this.isLowStock = false,
  });

  final String id;
  final String name;
  final String? brand;
  final ProductUnit unit;
  final double lowStockLimit;
  final bool isActive;
  final double totalStock;
  final double? currentSellingPrice;
  final double? nextPrice;
  final double? nextPriceAfterQty;
  final bool isLowStock;

  Product copyWith({
    String? id,
    String? name,
    Object? brand = _unset,
    ProductUnit? unit,
    double? lowStockLimit,
    bool? isActive,
    double? totalStock,
    Object? currentSellingPrice = _unset,
    Object? nextPrice = _unset,
    Object? nextPriceAfterQty = _unset,
    bool? isLowStock,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: identical(brand, _unset) ? this.brand : brand as String?,
      unit: unit ?? this.unit,
      lowStockLimit: lowStockLimit ?? this.lowStockLimit,
      isActive: isActive ?? this.isActive,
      totalStock: totalStock ?? this.totalStock,
      currentSellingPrice: identical(currentSellingPrice, _unset)
          ? this.currentSellingPrice
          : currentSellingPrice as double?,
      nextPrice:
          identical(nextPrice, _unset) ? this.nextPrice : nextPrice as double?,
      nextPriceAfterQty: identical(nextPriceAfterQty, _unset)
          ? this.nextPriceAfterQty
          : nextPriceAfterQty as double?,
      isLowStock: isLowStock ?? this.isLowStock,
    );
  }

  static const Object _unset = Object();

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String?,
      unit: ProductUnit.fromJson(json['unit'] as String? ?? 'bag'),
      lowStockLimit: NumberUtils.readDouble(json['low_stock_limit']),
      isActive: json['is_active'] as bool? ?? true,
      totalStock: NumberUtils.readDouble(json['total_stock']),
      currentSellingPrice:
          NumberUtils.readDoubleOrNull(json['current_selling_price']),
      nextPrice: NumberUtils.readDoubleOrNull(json['next_price']),
      nextPriceAfterQty:
          NumberUtils.readDoubleOrNull(json['next_price_after_qty']),
      isLowStock: json['is_low_stock'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'unit': unit.toJson(),
        'low_stock_limit': NumberUtils.roundQty(lowStockLimit),
        'is_active': isActive,
        'total_stock': NumberUtils.roundQty(totalStock),
        'current_selling_price': currentSellingPrice == null
            ? null
            : NumberUtils.roundMoney(currentSellingPrice!),
        'next_price':
            nextPrice == null ? null : NumberUtils.roundMoney(nextPrice!),
        'next_price_after_qty': nextPriceAfterQty == null
            ? null
            : NumberUtils.roundQty(nextPriceAfterQty!),
        'is_low_stock': isLowStock,
      };

  Map<String, dynamic> toInputJson() => {
        'name': name,
        'brand': brand,
        'unit': unit.toJson(),
        'low_stock_limit': NumberUtils.roundQty(lowStockLimit),
      };

  @override
  List<Object?> get props => [
        id,
        name,
        brand,
        unit,
        lowStockLimit,
        isActive,
        totalStock,
        currentSellingPrice,
        nextPrice,
        nextPriceAfterQty,
        isLowStock,
      ];
}
