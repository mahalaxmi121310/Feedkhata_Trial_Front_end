import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_strings.dart';
import '../domain/payment_mode.dart';
import '../errors/app_exception.dart';
import '../theme/app_spacing.dart';
import '../utils/currency_formatter.dart';
import '../utils/number_utils.dart';
import '../utils/validators.dart';
import 'app_snackbar.dart';
import 'app_text_field.dart';
import 'date_picker_field.dart';
import 'money_field.dart';
import 'payment_mode_selector.dart';
import 'primary_button.dart';

typedef PartyPaymentSubmit = Future<void> Function({
  required double amount,
  required PaymentMode mode,
  required DateTime paymentDate,
  String? note,
  required String idempotencyKey,
});

/// Shared cash/UPI party payment sheet (receive from customer / pay supplier).
class PartyPaymentSheet extends StatefulWidget {
  const PartyPaymentSheet({
    super.key,
    required this.title,
    required this.balanceLabel,
    required this.maxAmount,
    required this.submitLabel,
    required this.onSubmit,
  });

  final String title;
  final String balanceLabel;
  final double maxAmount;
  final String submitLabel;
  final PartyPaymentSubmit onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String balanceLabel,
    required double maxAmount,
    required String submitLabel,
    required PartyPaymentSubmit onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => PartyPaymentSheet(
        title: title,
        balanceLabel: balanceLabel,
        maxAmount: maxAmount,
        submitLabel: submitLabel,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<PartyPaymentSheet> createState() => _PartyPaymentSheetState();
}

class _PartyPaymentSheetState extends State<PartyPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late final String _idempotencyKey;
  PaymentMode _mode = PaymentMode.cash;
  late DateTime _paymentDate;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = const Uuid().v4();
    final now = DateTime.now();
    _paymentDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final amount = NumberUtils.roundMoney(
      double.parse(_amountController.text.trim()),
    );
    setState(() => _isSubmitting = true);

    try {
      await widget.onSubmit(
        amount: amount,
        mode: _mode,
        paymentDate: _paymentDate,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        idempotencyKey: _idempotencyKey,
      );
      if (!mounted) return;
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
    final maxAmount = NumberUtils.roundMoney(widget.maxAmount);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md + bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${widget.balanceLabel}: ${CurrencyFormatter.format(maxAmount)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            MoneyField(
              controller: _amountController,
              label: AppStrings.amount,
              allowZero: false,
              enabled: !_isSubmitting,
              textInputAction: TextInputAction.next,
              validator: Validators.paymentAmount(maxAmount),
            ),
            const SizedBox(height: AppSpacing.md),
            const FieldLabel(AppStrings.paymentMode),
            PaymentModeSelector(
              value: _mode,
              allowedModes: const [PaymentMode.cash, PaymentMode.upi],
              onChanged: _isSubmitting
                  ? (_) {}
                  : (mode) => setState(() => _mode = mode),
            ),
            const SizedBox(height: AppSpacing.md),
            DatePickerField(
              value: _paymentDate,
              label: AppStrings.paymentDate,
              enabled: !_isSubmitting,
              onChanged: (date) => setState(() => _paymentDate = date),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _noteController,
              label: AppStrings.note,
              enabled: !_isSubmitting,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: widget.submitLabel,
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
