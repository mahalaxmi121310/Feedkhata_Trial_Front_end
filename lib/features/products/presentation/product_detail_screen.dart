import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/domain/product_unit.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/pill_tabs.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../domain/models/product.dart';
import 'product_providers.dart';
import 'widgets/product_batches_tab.dart';
import 'widgets/product_history_tab.dart';
import 'widgets/product_overview_tab.dart';
import 'widgets/product_qty_label.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  Future<void> _toggleStatus(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final activating = !product.isActive;
    final confirmed = await ConfirmDialog.show(
      context,
      title: activating
          ? AppStrings.activateProduct
          : AppStrings.deactivateProduct,
      message: activating
          ? AppStrings.activateProductMessage
          : AppStrings.deactivateProductMessage,
      confirmLabel: AppStrings.confirm,
      isDestructive: !activating,
    );
    if (!confirmed) return;

    try {
      await ref.read(productRepositoryProvider).updateStatus(
            productId: product.id,
            isActive: activating,
          );
      if (!context.mounted) return;
      invalidateAfterProductMutation(ref, productId: productId);
      AppSnackbar.success(context, AppStrings.successGeneric);
    } on AppException catch (e) {
      if (!context.mounted) return;
      AppSnackbar.showErrorFromException(context, e);
    } catch (_) {
      if (!context.mounted) return;
      AppSnackbar.error(context, AppStrings.unknownError);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(productDetailProvider(productId));

    return async.when(
      loading: () => Scaffold(
        appBar: GradientAppBar(title: const Text(AppStrings.productDetail)),
        body: const LoadingView(),
      ),
      error: (error, _) => Scaffold(
        appBar: GradientAppBar(title: const Text(AppStrings.productDetail)),
        body: ErrorState(
          message: error is AppException
              ? error.userMessage
              : AppStrings.somethingWentWrong,
          onRetry: () => ref.invalidate(productDetailProvider(productId)),
        ),
      ),
      data: (product) => _ProductDetailBody(
        product: product,
        onEdit: () => context.push('/stock/${product.id}/edit'),
        onToggleStatus: () => _toggleStatus(context, ref, product),
      ),
    );
  }
}

enum _MenuAction { toggleStatus }

class _ProductDetailBody extends StatelessWidget {
  const _ProductDetailBody({
    required this.product,
    required this.onEdit,
    required this.onToggleStatus,
  });

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final unitLabel =
        product.unit == ProductUnit.kg ? AppStrings.unitKg : AppStrings.unitBag;
    final subtitle = [
      if (product.brand?.isNotEmpty == true) product.brand!,
      unitLabel,
    ].join(' · ');
    final selling = product.currentSellingPrice == null
        ? AppStrings.emDash
        : CurrencyFormatter.format(product.currentSellingPrice!);
    final level = stockLevelFor(product.totalStock, product.lowStockLimit);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: GradientAppBar(
          title: const Text(AppStrings.productDetail),
          actions: [
            IconButton(
              tooltip: AppStrings.editProduct,
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            PopupMenuButton<_MenuAction>(
              onSelected: (_) => onToggleStatus(),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _MenuAction.toggleStatus,
                  child: Text(
                    product.isActive
                        ? AppStrings.deactivateAction
                        : AppStrings.activateAction,
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeroCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: HeroTitle(product.name)),
                            if (!product.isActive)
                              const TagPill(
                                text: AppStrings.statusInactive,
                                color: Colors.white,
                              )
                            else if (level == StockLevel.low)
                              TagPill(
                                text: product.totalStock <= 0
                                    ? AppStrings.statusOut
                                    : AppStrings.statusLow,
                                color: AppColors.lime,
                              ),
                          ],
                        ),
                        HeroLabel(subtitle),
                        const SizedBox(height: 8),
                        const HeroLabel(AppStrings.inStock),
                        HeroValue(
                          text: formatProductQty(
                            product.totalStock,
                            product.unit,
                          ),
                        ),
                        HeroLabel(
                          '${AppStrings.selling} $selling · '
                          '${AppStrings.lowStockLimit} '
                          '${formatProductQty(product.lowStockLimit, product.unit)}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Builder(
                    builder: (context) => Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: AppStrings.adjustStock,
                            onPressed: () =>
                                DefaultTabController.of(context).animateTo(1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onEdit,
                            child: const Text(AppStrings.edit),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const PillTabBar(
                    labels: [
                      AppStrings.overview,
                      AppStrings.batches,
                      AppStrings.history,
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ProductOverviewTab(product: product),
                  ProductBatchesTab(product: product),
                  ProductHistoryTab(
                    productId: product.id,
                    unit: product.unit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
