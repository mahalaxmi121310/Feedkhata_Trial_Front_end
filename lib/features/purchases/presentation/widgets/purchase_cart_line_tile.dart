import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../purchase_form_controller.dart';

class PurchaseCartLineTile extends ConsumerStatefulWidget {
  const PurchaseCartLineTile({
    super.key,
    required this.index,
    required this.line,
  });

  final int index;
  final PurchaseCartLine line;

  @override
  ConsumerState<PurchaseCartLineTile> createState() =>
      _PurchaseCartLineTileState();
}

class _PurchaseCartLineTileState extends ConsumerState<PurchaseCartLineTile> {
  late final TextEditingController _qtyController;
  late final TextEditingController _buyController;
  late final TextEditingController _sellController;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(text: _qtyText(widget.line.qty));
    _buyController =
        TextEditingController(text: _moneyText(widget.line.purchasePrice));
    _sellController =
        TextEditingController(text: _moneyText(widget.line.sellingPrice));
  }

  @override
  void didUpdateWidget(PurchaseCartLineTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.line.qty != widget.line.qty) {
      final text = _qtyText(widget.line.qty);
      if (_qtyController.text != text) _qtyController.text = text;
    }
    if (oldWidget.line.purchasePrice != widget.line.purchasePrice) {
      final text = _moneyText(widget.line.purchasePrice);
      if (_buyController.text != text) _buyController.text = text;
    }
    if (oldWidget.line.sellingPrice != widget.line.sellingPrice) {
      final text = _moneyText(widget.line.sellingPrice);
      if (_sellController.text != text) _sellController.text = text;
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _buyController.dispose();
    _sellController.dispose();
    super.dispose();
  }

  String _qtyText(double qty) {
    final rounded = NumberUtils.roundQty(qty);
    if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
    return rounded.toString();
  }

  String _moneyText(double value) {
    final rounded = NumberUtils.roundMoney(value);
    if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
    return rounded.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final line = widget.line;
    final controller = ref.read(purchaseFormControllerProvider.notifier);
    final hasPrevious = line.previousPurchasePrice != null &&
        line.previousSellingPrice != null;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    line.productName,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: AppStrings.delete,
                  onPressed: () => controller.removeLine(widget.index),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              controller: _qtyController,
              label: AppStrings.qty,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              inputFormatters: [
                DecimalTextInputFormatter(maxDecimals: 3),
              ],
              validator: Validators.quantity,
              onChanged: (value) {
                final parsed = double.tryParse(value.trim());
                if (parsed == null || parsed <= 0) return;
                controller.setQty(widget.index, parsed);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _buyController,
                    label: AppStrings.purchasePrice,
                    prefixText: '${AppStrings.rupeePrefix} ',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      DecimalTextInputFormatter(maxDecimals: 2),
                    ],
                    validator: Validators.money,
                    onChanged: (value) {
                      final parsed = double.tryParse(value.trim());
                      if (parsed == null || parsed < 0) return;
                      controller.setPurchasePrice(widget.index, parsed);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppTextField(
                    controller: _sellController,
                    label: AppStrings.sellingPrice,
                    prefixText: '${AppStrings.rupeePrefix} ',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      DecimalTextInputFormatter(maxDecimals: 2),
                    ],
                    validator: Validators.money,
                    onChanged: (value) {
                      final parsed = double.tryParse(value.trim());
                      if (parsed == null || parsed < 0) return;
                      controller.setSellingPrice(widget.index, parsed);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text(AppStrings.lineTotal, style: theme.textTheme.bodyMedium),
                const Spacer(),
                Text(
                  CurrencyFormatter.format(line.lineTotal),
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
            if (hasPrevious) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppStrings.previousBatchPrices(
                  CurrencyFormatter.format(line.previousPurchasePrice!),
                  CurrencyFormatter.format(line.previousSellingPrice!),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (line.sellingBelowPurchase) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppStrings.sellingBelowPurchase,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.warning,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
