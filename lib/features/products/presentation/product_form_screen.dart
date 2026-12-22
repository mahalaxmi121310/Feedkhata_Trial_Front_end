import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/domain/product_unit.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/number_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/pill_tabs.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/models/product.dart';
import 'product_providers.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.productId});

  final String? productId;

  bool get isEditing => productId != null;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _lowStockController = TextEditingController(text: '0');

  ProductUnit _unit = ProductUnit.bag;
  bool _initialized = false;
  bool _isSubmitting = false;
  bool _dirty = false;
  Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _lowStockController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
    if (_fieldErrors.isNotEmpty) setState(() => _fieldErrors = {});
  }

  void _applyProduct(Product product) {
    _nameController.text = product.name;
    _brandController.text = product.brand ?? '';
    _lowStockController.text = NumberUtils.roundQty(product.lowStockLimit)
        .toString();
    _unit = product.unit;
    _initialized = true;
    _dirty = false;
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    return ConfirmDialog.show(
      context,
      title: AppStrings.discardChanges,
      message: AppStrings.discardChangesMessage,
      confirmLabel: AppStrings.discard,
      isDestructive: true,
    );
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

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _fieldErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final repo = ref.read(productRepositoryProvider);
    final name = _nameController.text;
    final brand = _brandController.text.trim();
    final lowStock = NumberUtils.roundQty(
      double.parse(_lowStockController.text.trim()),
    );

    try {
      final Product saved;
      if (widget.isEditing) {
        saved = await repo.update(
          productId: widget.productId!,
          name: name,
          brand: brand.isEmpty ? null : brand,
          unit: _unit,
          lowStockLimit: lowStock,
        );
      } else {
        saved = await repo.create(
          name: name,
          brand: brand.isEmpty ? null : brand,
          unit: _unit,
          lowStockLimit: lowStock,
        );
      }

      if (!mounted) return;
      _dirty = false;
      invalidateAfterProductMutation(
        ref,
        productId: widget.isEditing ? widget.productId : saved.id,
      );
      AppSnackbar.success(context, AppStrings.productSaved);
      if (widget.isEditing) {
        context.pop();
      } else {
        context.replace('/stock/${saved.id}');
      }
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
    final title =
        widget.isEditing ? AppStrings.editProduct : AppStrings.addProduct;

    if (widget.isEditing && !_initialized) {
      final async = ref.watch(productDetailProvider(widget.productId!));
      return async.when(
        loading: () => Scaffold(
          appBar: GradientAppBar(title: Text(title)),
          body: const LoadingView(),
        ),
        error: (error, _) => Scaffold(
          appBar: GradientAppBar(title: Text(title)),
          body: ErrorState(
            message: error is AppException
                ? error.userMessage
                : AppStrings.somethingWentWrong,
            onRetry: () =>
                ref.invalidate(productDetailProvider(widget.productId!)),
          ),
        ),
        data: (product) {
          if (!_initialized) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _initialized) return;
              setState(() => _applyProduct(product));
            });
          }
          return _buildFormScaffold(title);
        },
      );
    }

    return _buildFormScaffold(title);
  }

  Widget _buildFormScaffold(String title) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && mounted) context.pop();
      },
      child: Scaffold(
        appBar: GradientAppBar(
          title: Text(title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (await _confirmDiscard() && mounted) context.pop();
            },
          ),
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                AppTextField(
                  controller: _nameController,
                  label: AppStrings.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: 160,
                  enabled: !_isSubmitting,
                  validator: _fieldValidator('name', Validators.name),
                  onChanged: (_) => _markDirty(),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _brandController,
                  label: AppStrings.brand,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  enabled: !_isSubmitting,
                  onChanged: (_) => _markDirty(),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledField(
                  label: AppStrings.unit,
                  child: PillTabs<ProductUnit>(
                    values: const [ProductUnit.bag, ProductUnit.kg],
                    labelOf: (u) => u == ProductUnit.bag
                        ? AppStrings.unitBag
                        : AppStrings.unitKg,
                    selected: _unit,
                    enabled: !_isSubmitting,
                    onChanged: (value) {
                      setState(() => _unit = value);
                      _markDirty();
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _lowStockController,
                  label: AppStrings.lowStockLimit,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  inputFormatters: [DecimalTextInputFormatter(maxDecimals: 3)],
                  enabled: !_isSubmitting,
                  validator: _fieldValidator(
                    'low_stock_limit',
                    Validators.nonNegativeQty,
                  ),
                  onChanged: (_) => _markDirty(),
                  onFieldSubmitted: (_) => _submit(),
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
