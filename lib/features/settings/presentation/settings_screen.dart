import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/number_utils.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_view.dart';
import '../../books/presentation/book_providers.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../domain/models/shop_settings.dart';
import 'settings_providers.dart';
import 'widgets/settings_form_body.dart';
import 'widgets/theme_mode_section.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _openingCashController = TextEditingController();
  final _openingUpiController = TextEditingController();

  bool _initialized = false;
  bool _isSubmitting = false;
  String _language = 'en';
  Map<String, String> _fieldErrors = {};

  static const _languages = <({String code, String label})>[
    (code: 'en', label: AppStrings.languageEnglish),
    (code: 'mr', label: AppStrings.languageMarathi),
    (code: 'hi', label: AppStrings.languageHindi),
  ];

  @override
  void dispose() {
    _shopNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _openingCashController.dispose();
    _openingUpiController.dispose();
    super.dispose();
  }

  void _applySettings(ShopSettings settings) {
    _shopNameController.text = settings.name ?? '';
    _ownerNameController.text = settings.ownerName ?? '';
    _phoneController.text = settings.phone ?? '';
    _openingCashController.text = _moneyText(settings.openingCash);
    _openingUpiController.text = _moneyText(settings.openingUpi);
    _language = switch (settings.language) {
      'mr' || 'hi' => settings.language!,
      _ => 'en',
    };
    _initialized = true;
    _fieldErrors = {};
  }

  String _moneyText(double? value) {
    if (value == null) return '0';
    final rounded = NumberUtils.roundMoney(value);
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    return rounded.toStringAsFixed(2);
  }

  FormFieldValidator<String> _fieldValidator(
    String field,
    String? Function(String?) validator,
  ) {
    return (value) {
      final server = _fieldErrors[field];
      if (server != null) return server;
      return validator(value);
    };
  }

  void _clearFieldErrors() {
    if (_fieldErrors.isNotEmpty) setState(() => _fieldErrors = {});
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _fieldErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final phone = _phoneController.text.trim();
    final openingCash = double.parse(_openingCashController.text.trim());
    final openingUpi = double.parse(_openingUpiController.text.trim());

    final draft = ShopSettings(
      name: _shopNameController.text.trim(),
      ownerName: _ownerNameController.text.trim(),
      phone: phone.isEmpty ? null : phone,
      openingCash: NumberUtils.roundMoney(openingCash),
      openingUpi: NumberUtils.roundMoney(openingUpi),
      language: _language,
    );

    try {
      await ref.read(settingsRepositoryProvider).updateSettings(draft);
      if (!mounted) return;
      ref.invalidate(shopSettingsProvider);
      ref.invalidate(dashboardProvider);
      ref.invalidate(bookLedgerProvider(BookLedgerKind.cash));
      ref.invalidate(bookLedgerProvider(BookLedgerKind.upi));
      AppSnackbar.success(context, AppStrings.settingsSaved);
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() => _fieldErrors = e.fieldErrors);
      if (_fieldErrors.isEmpty) {
        AppSnackbar.showErrorFromException(context, e);
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _formKey.currentState?.validate();
        });
      }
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
    final settingsAsync = ref.watch(shopSettingsProvider);

    return Scaffold(
      appBar: GradientAppBar(title: const Text(AppStrings.settings)),
      body: settingsAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorState(
          message: error is AppException
              ? error.userMessage
              : AppStrings.somethingWentWrong,
          onRetry: () => ref.invalidate(shopSettingsProvider),
        ),
        data: (settings) {
          if (!_initialized) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _initialized) return;
              setState(() => _applySettings(settings));
            });
            return const LoadingView();
          }
          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Form(
              key: _formKey,
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(shopSettingsProvider);
                  final latest = await ref.read(shopSettingsProvider.future);
                  if (!mounted) return;
                  setState(() => _applySettings(latest));
                },
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SettingsFormBody(
                      shopNameController: _shopNameController,
                      ownerNameController: _ownerNameController,
                      phoneController: _phoneController,
                      openingCashController: _openingCashController,
                      openingUpiController: _openingUpiController,
                      language: _language,
                      languages: _languages,
                      isSubmitting: _isSubmitting,
                      fieldValidator: _fieldValidator,
                      onFieldChanged: _clearFieldErrors,
                      onLanguageChanged: (value) {
                        setState(() => _language = value);
                        _clearFieldErrors();
                      },
                      onSubmit: _submit,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const ThemeModeSection(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
