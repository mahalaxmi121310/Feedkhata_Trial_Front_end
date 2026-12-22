import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/date_picker_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/models/batch.dart';
import '../../domain/models/product.dart';
import '../../domain/models/stock_adjustment_draft.dart';
import '../product_providers.dart';
import 'product_qty_label.dart';

class StockAdjustmentSheet extends StatefulWidget {
  const StockAdjustmentSheet({
    super.key,
    required this.product,
    required this.batch,
    required this.onSubmit,
  });

  final Product product;
  final Batch batch;
  final Future<void> Function(StockAdjustmentDraft draft) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required WidgetRef ref,
    required Product product,
    required Batch batch,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StockAdjustmentSheet(
        product: product,
        batch: batch,
        onSubmit: (draft) {
          return ref.read(productRepositoryProvider).createAdjustment(draft);
        },
      ),
    );
  }

  @override
  State<StockAdjustmentSheet> createState() => _StockAdjustmentSheetState();
}

class _StockAdjustmentSheetState extends State<StockAdjustmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  final _reasonController = TextEditingController();

  late DateTime _adjustmentDate;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _adjustmentDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  String? _validateQty(String? value) {
    final base = Validators.qtyChange(value);
    if (base != null) return base;
    final qty = NumberUtils.roundQty(double.parse(value!.trim()));
    final remaining = NumberUtils.roundQty(widget.batch.qtyRemaining);
    final purchased = NumberUtils.roundQty(widget.batch.qtyPurchased);
    if (qty < 0 && -qty > remaining) {
      return AppStrings.invalidNegativeAdjustment(
        formatProductQty(remaining, widget.product.unit),
      );
    }
    final maxIncrease = NumberUtils.roundQty(purchased - remaining);
    if (qty > 0 && qty > maxIncrease) {
      return AppStrings.invalidPositiveAdjustment(
        formatProductQty(maxIncrease, widget.product.unit),
      );
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final draft = StockAdjustmentDraft(
      batchId: widget.batch.id,
      qtyChange: NumberUtils.roundQty(double.parse(_qtyController.text.trim())),
      reason: _reasonController.text.trim(),
      adjustmentDate: _adjustmentDate,
    );

    try {
      await widget.onSubmit(draft);
      if (!mounted) return;
      AppSnackbar.success(context, AppStrings.stockAdjusted);
      Navigator.of(context).pop(true);
    } on AppException catch (e) {
      if (!mounted) return;
      AppSnackbar.showErrorFromException(context, e);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, AppStrings.unknownError);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final remaining = NumberUtils.roundQty(widget.batch.qtyRemaining);
    final purchased = NumberUtils.roundQty(widget.batch.qtyPurchased);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md + bottom,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.adjustStock,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.product.name,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppStrings.remainingOfPurchased(
                  formatProductQty(remaining, widget.product.unit),
                  formatProductQty(purchased, widget.product.unit),
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _qtyController,
                label: AppStrings.qtyChange,
                helperText: AppStrings.qtyChangeHelper,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  SignedDecimalTextInputFormatter(maxDecimals: 3),
                ],
                enabled: !_isSubmitting,
                validator: _validateQty,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _reasonController,
                label: AppStrings.reason,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLength: 255,
                maxLines: 2,
                enabled: !_isSubmitting,
                validator: Validators.reason,
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.md),
              DatePickerField(
                value: _adjustmentDate,
                label: AppStrings.adjustmentDate,
                enabled: !_isSubmitting,
                onChanged: (date) => setState(() => _adjustmentDate = date),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: AppStrings.save,
                onPressed: _submit,
                isLoading: _isSubmitting,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
