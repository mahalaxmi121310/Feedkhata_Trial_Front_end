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
import '../../../../core/widgets/status_badge.dart';
import '../sale_form_controller.dart';
import 'sale_allocation_text.dart';

class SaleCartLineTile extends ConsumerStatefulWidget {
  const SaleCartLineTile({
    super.key,
    required this.index,
    required this.line,
    required this.isPreviewLoading,
  });

  final int index;
  final SaleCartLine line;
  final bool isPreviewLoading;

  @override
  ConsumerState<SaleCartLineTile> createState() => _SaleCartLineTileState();
}

class _SaleCartLineTileState extends ConsumerState<SaleCartLineTile> {
  late final TextEditingController _qtyController;
  late final TextEditingController _rateController;
  bool _rateFocused = false;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(text: _qtyText(widget.line.qty));
    _rateController = TextEditingController(text: _rateText(widget.line));
  }

  @override
  void didUpdateWidget(SaleCartLineTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.line.qty != widget.line.qty) {
      final text = _qtyText(widget.line.qty);
      if (_qtyController.text != text) {
        _qtyController.text = text;
      }
    }
    if (!_rateFocused) {
      final text = _rateText(widget.line);
      if (_rateController.text != text) {
        _rateController.text = text;
      }
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  String _qtyText(double qty) {
    final rounded = NumberUtils.roundQty(qty);
    if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
    return rounded.toString();
  }

  String _rateText(SaleCartLine line) {
    final rate = line.displayRate;
    if (rate == null) return '';
    final rounded = NumberUtils.roundMoney(rate);
    if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
    return rounded.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final line = widget.line;
    final controller = ref.read(saleFormControllerProvider.notifier);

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
                  child: Text(line.productName, style: theme.textTheme.titleSmall),
                ),
                if (line.isRateOverridden)
                  const StatusBadge(kind: StatusBadgeKind.rateChanged),
                IconButton(
                  tooltip: AppStrings.delete,
                  onPressed: () => controller.removeLine(widget.index),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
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
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Focus(
                    onFocusChange: (hasFocus) {
                      _rateFocused = hasFocus;
                      if (!hasFocus) {
                        final parsed =
                            double.tryParse(_rateController.text.trim());
                        if (parsed == null) {
                          _rateController.text = _rateText(line);
                          return;
                        }
                        controller.setOverrideRate(widget.index, parsed);
                      }
                    },
                    child: AppTextField(
                      controller: _rateController,
                      label: AppStrings.rate,
                      prefixText: '${AppStrings.rupeePrefix} ',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        DecimalTextInputFormatter(maxDecimals: 2),
                      ],
                      validator: Validators.positiveMoney,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text(
                  AppStrings.lineTotal,
                  style: theme.textTheme.bodyMedium,
                ),
                const Spacer(),
                Text(
                  CurrencyFormatter.format(line.lineTotal),
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
            if (widget.isPreviewLoading) ...[
              const SizedBox(height: AppSpacing.sm),
              const LinearProgressIndicator(minHeight: AppSizes.hairline),
            ] else if (line.allocations.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              SaleAllocationText(allocations: line.allocations),
            ],
            if (line.exceedsStock) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppStrings.stockAboveAvailable,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.warning,
                ),
              ),
            ],
            if (line.insufficientAvailable != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppStrings.availableStockLabel(
                  NumberUtils.roundQty(line.insufficientAvailable!).toString(),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
