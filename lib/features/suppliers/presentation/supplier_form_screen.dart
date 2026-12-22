import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/party_form.dart';
import '../domain/models/supplier.dart';
import 'supplier_providers.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class SupplierFormScreen extends ConsumerStatefulWidget {
  const SupplierFormScreen({super.key, this.supplierId});

  final String? supplierId;

  bool get isEditing => supplierId != null;

  @override
  ConsumerState<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends ConsumerState<SupplierFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _villageController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  bool _initialized = false;
  bool _isSubmitting = false;
  bool _dirty = false;
  Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _villageController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
    if (_fieldErrors.isNotEmpty) setState(() => _fieldErrors = {});
  }

  void _applySupplier(Supplier supplier) {
    _nameController.text = supplier.name;
    _phoneController.text = supplier.phone ?? '';
    _villageController.text = supplier.village ?? '';
    _addressController.text = supplier.address ?? '';
    _notesController.text = supplier.notes ?? '';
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

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _fieldErrors = {});
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final repo = ref.read(supplierRepositoryProvider);
    final name = _nameController.text;
    final phone = _phoneController.text.trim();
    final village = _villageController.text.trim();
    final address = _addressController.text.trim();
    final notes = _notesController.text.trim();

    try {
      final Supplier saved;
      if (widget.isEditing) {
        saved = await repo.update(
          supplierId: widget.supplierId!,
          name: name,
          phone: phone.isEmpty ? null : phone,
          village: village.isEmpty ? null : village,
          address: address.isEmpty ? null : address,
          notes: notes.isEmpty ? null : notes,
        );
      } else {
        saved = await repo.create(
          name: name,
          phone: phone.isEmpty ? null : phone,
          village: village.isEmpty ? null : village,
          address: address.isEmpty ? null : address,
          notes: notes.isEmpty ? null : notes,
        );
      }

      if (!mounted) return;
      _dirty = false;
      ref.invalidate(suppliersListProvider);
      if (widget.isEditing) {
        ref.invalidate(supplierDetailProvider(widget.supplierId!));
      }
      AppSnackbar.success(context, AppStrings.supplierSaved);
      if (widget.isEditing) {
        context.pop();
      } else {
        context.replace('/more/suppliers/${saved.id}');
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
        widget.isEditing ? AppStrings.editSupplier : AppStrings.addSupplier;

    if (widget.isEditing && !_initialized) {
      final async = ref.watch(supplierDetailProvider(widget.supplierId!));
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
                ref.invalidate(supplierDetailProvider(widget.supplierId!)),
          ),
        ),
        data: (supplier) {
          if (!_initialized) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _initialized) return;
              setState(() => _applySupplier(supplier));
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
          child: PartyForm(
            formKey: _formKey,
            nameController: _nameController,
            phoneController: _phoneController,
            villageController: _villageController,
            addressController: _addressController,
            notesController: _notesController,
            fieldErrors: _fieldErrors,
            isSubmitting: _isSubmitting,
            onChanged: _markDirty,
            onSubmit: _submit,
          ),
        ),
      ),
    );
  }
}
