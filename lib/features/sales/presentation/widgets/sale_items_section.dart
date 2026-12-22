import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/searchable_select_sheet.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../products/domain/models/product.dart';
import '../../../products/presentation/product_providers.dart';
import '../../../products/presentation/widgets/product_qty_label.dart';
import '../sale_form_controller.dart';
import 'sale_cart_line_tile.dart';

class SaleItemsSection extends ConsumerWidget {
  const SaleItemsSection({super.key});

  Future<void> _addProduct(BuildContext context, WidgetRef ref) async {
    final result =
        await ref.read(productRepositoryProvider).list(limit: 200);
    if (!context.mounted) return;

    final sellable = result.items
        .where((p) => p.isActive && p.totalStock > 0)
        .toList();

    final picked = await SearchableSelectSheet.show<Product>(
      context: context,
      title: AppStrings.selectProduct,
      items: sellable,
      labelOf: (p) => p.name,
      subtitleOf: (p) {
        final stock = formatProductQty(p.totalStock, p.unit);
        final price = p.currentSellingPrice == null
            ? AppStrings.emDash
            : CurrencyFormatter.format(p.currentSellingPrice!);
        return AppStrings.productStockPrice(stock, price);
      },
    );

    if (!context.mounted || picked == null) return;
    ref.read(saleFormControllerProvider.notifier).addProduct(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(saleFormControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: AppStrings.items,
          actionLabel: AppStrings.addProductToSale,
          onAction: () => _addProduct(context, ref),
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.lines.isEmpty)
          Text(
            AppStrings.noSaleItems,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          )
        else
          for (var i = 0; i < state.lines.length; i++)
            SaleCartLineTile(
              index: i,
              line: state.lines[i],
              isPreviewLoading: state.isPreviewLoading,
            ),
      ],
    );
  }
}
