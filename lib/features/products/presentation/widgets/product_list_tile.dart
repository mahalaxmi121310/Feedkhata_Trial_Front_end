import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/product_unit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/models/product.dart';
import 'product_qty_label.dart';

/// Stock list row (prototype: initial avatar, name, brand · price/unit,
/// quantity with Low/Out tag).
class ProductListTile extends StatelessWidget {
  const ProductListTile({
    super.key,
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final level = stockLevelFor(product.totalStock, product.lowStockLimit);
    final out = product.totalStock <= 0;
    final price = product.currentSellingPrice;
    final unit = product.unit == ProductUnit.kg ? 'kg' : 'bag';
    final subtitle = [
      if (product.brand != null && product.brand!.isNotEmpty) product.brand!,
      if (price != null) '${CurrencyFormatter.format(price)}/$unit',
    ].join(' · ');

    final Widget? tag = !product.isActive
        ? const StatusBadge(kind: StatusBadgeKind.inactive)
        : out
            ? const TagPill(text: AppStrings.statusOut, color: AppColors.error)
            : level == StockLevel.low
                ? const TagPill(
                    text: AppStrings.statusLow,
                    color: AppColors.warning,
                  )
                : null;

    return ListRow(
      title: product.name,
      subtitle: subtitle,
      avatarName: product.name,
      trailingText: formatProductQty(product.totalStock, product.unit),
      trailingColor: out
          ? AppColors.error
          : level == StockLevel.low
              ? AppColors.warning
              : null,
      trailingTag: tag,
      onTap: onTap,
    );
  }
}
