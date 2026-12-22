import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/money_field.dart';
import '../../../../core/widgets/primary_button.dart';

class SettingsFormBody extends StatelessWidget {
  const SettingsFormBody({
    super.key,
    required this.shopNameController,
    required this.ownerNameController,
    required this.phoneController,
    required this.openingCashController,
    required this.openingUpiController,
    required this.language,
    required this.languages,
    required this.isSubmitting,
    required this.fieldValidator,
    required this.onFieldChanged,
    required this.onLanguageChanged,
    required this.onSubmit,
  });

  final TextEditingController shopNameController;
  final TextEditingController ownerNameController;
  final TextEditingController phoneController;
  final TextEditingController openingCashController;
  final TextEditingController openingUpiController;
  final String language;
  final List<({String code, String label})> languages;
  final bool isSubmitting;
  final FormFieldValidator<String> Function(
    String field,
    String? Function(String?) validator,
  ) fieldValidator;
  final VoidCallback onFieldChanged;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: shopNameController,
          label: AppStrings.shopName,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          maxLength: 160,
          enabled: !isSubmitting,
          validator: fieldValidator('name', Validators.name),
          onChanged: (_) => onFieldChanged(),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: ownerNameController,
          label: AppStrings.ownerName,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          maxLength: 160,
          enabled: !isSubmitting,
          validator: fieldValidator('owner_name', Validators.name),
          onChanged: (_) => onFieldChanged(),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: phoneController,
          label: AppStrings.phone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          inputFormatters: [PhoneDigitsInputFormatter()],
          enabled: !isSubmitting,
          validator: fieldValidator('phone', Validators.phoneOptional),
          onChanged: (_) => onFieldChanged(),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: MoneyField(
                controller: openingCashController,
                label: AppStrings.openingCash,
                enabled: !isSubmitting,
                validator: fieldValidator('opening_cash', Validators.money),
                onChanged: (_) => onFieldChanged(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MoneyField(
                controller: openingUpiController,
                label: AppStrings.openingUpi,
                enabled: !isSubmitting,
                textInputAction: TextInputAction.done,
                validator: fieldValidator('opening_upi', Validators.money),
                onChanged: (_) => onFieldChanged(),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const _OpeningBalanceWarning(),
        const SizedBox(height: AppSpacing.md),
        LabeledField(
          label: AppStrings.language,
          child: DropdownButtonFormField<String>(
            initialValue: language,
            items: [
              for (final lang in languages)
                DropdownMenuItem(
                  value: lang.code,
                  child: Text(lang.label),
                ),
            ],
            onChanged: isSubmitting
                ? null
                : (value) {
                    if (value == null) return;
                    onLanguageChanged(value);
                  },
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: AppStrings.save,
          isLoading: isSubmitting,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}

class _OpeningBalanceWarning extends StatelessWidget {
  const _OpeningBalanceWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 14)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppStrings.openingBalanceWarning,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
