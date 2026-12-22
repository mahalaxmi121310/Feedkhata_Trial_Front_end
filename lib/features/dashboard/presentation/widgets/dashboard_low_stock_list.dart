import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../products/domain/models/product.dart';
import '../../../products/presentation/widgets/product_qty_label.dart';

/// "Low-stock alerts" card: product rows with stock and a Low / Out tag.
class DashboardLowStockList extends StatelessWidget {
  const DashboardLowStockList({
    super.key,
    required this.products,
  });

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return SectionCard(
      title: AppStrings.lowStockProducts,
      action: TextButton(
        onPressed: () => context.push('/more/reports/low-stock'),
        child: const Text(AppStrings.reports),
      ),
      children: [
        for (final product in products)
          ListRow(
            avatarName: product.name,
            title: product.name,
            subtitle: product.brand,
            trailingText: formatProductQty(product.totalStock, product.unit),
            trailingTag: NumberUtils.roundQty(product.totalStock) <= 0
                ? const TagPill(text: AppStrings.statusOut, color: AppColors.error)
                : const TagPill(
                    text: AppStrings.statusLow,
                    color: AppColors.warning,
                  ),
            onTap: () => context.push('/stock/${product.id}'),
          ),
      ],
    );
  }
}
