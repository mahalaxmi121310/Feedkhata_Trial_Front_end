import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';
import '../utils/input_formatters.dart';
import '../utils/validators.dart';
import 'app_text_field.dart';
import 'primary_button.dart';

/// Shared name / phone / village / address / notes form for customers & suppliers.
class PartyForm extends StatelessWidget {
  const PartyForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.phoneController,
    required this.villageController,
    required this.addressController,
    required this.notesController,
    required this.fieldErrors,
    required this.isSubmitting,
    required this.onChanged,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController villageController;
  final TextEditingController addressController;
  final TextEditingController notesController;
  final Map<String, String> fieldErrors;
  final bool isSubmitting;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;

  FormFieldValidator<String> _fieldValidator(
    String field,
    String? Function(String?) validator,
  ) {
    return (value) {
      final server = fieldErrors[field];
      if (server != null) return server;
      return validator(value);
    };
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppTextField(
            controller: nameController,
            label: AppStrings.name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            enabled: !isSubmitting,
            validator: _fieldValidator('name', Validators.name),
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: phoneController,
            label: AppStrings.phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            inputFormatters: [PhoneDigitsInputFormatter()],
            enabled: !isSubmitting,
            validator: _fieldValidator('phone', Validators.phoneOptional),
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: villageController,
            label: AppStrings.village,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            enabled: !isSubmitting,
            validator: _fieldValidator('village', (_) => null),
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: addressController,
            label: AppStrings.address,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            maxLines: 2,
            enabled: !isSubmitting,
            validator: _fieldValidator('address', (_) => null),
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: notesController,
            label: AppStrings.notes,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLines: 3,
            enabled: !isSubmitting,
            validator: _fieldValidator('notes', (_) => null),
            onChanged: (_) => onChanged(),
            onFieldSubmitted: (_) => onSubmit(),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: AppStrings.save,
            isLoading: isSubmitting,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}
