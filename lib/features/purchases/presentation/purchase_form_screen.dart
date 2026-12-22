import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/date_picker_field.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/sticky_bottom_bar.dart';
import 'purchase_form_controller.dart';
import 'purchase_providers.dart';
import 'widgets/purchase_items_section.dart';
import 'widgets/purchase_payment_section.dart';
import 'widgets/purchase_supplier_section.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class PurchaseFormScreen extends ConsumerStatefulWidget {
  const PurchaseFormScreen({
    super.key,
    this.purchaseId,
    this.initialSupplierId,
  });

  final String? purchaseId;
  final String? initialSupplierId;

  bool get isEditing => purchaseId != null;

  @override
  ConsumerState<PurchaseFormScreen> createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends ConsumerState<PurchaseFormScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = ref.read(purchaseFormControllerProvider.notifier);
      if (widget.purchaseId != null) {
        controller.loadForEdit(widget.purchaseId!);
      } else {
        final supplierId = widget.initialSupplierId;
        if (supplierId != null && supplierId.isNotEmpty) {
          controller.seedSupplier(supplierId);
        }
      }
    });
  }

  Future<bool> _onWillPop() async {
    final state = ref.read(purchaseFormControllerProvider);
    if (!state.hasItems && state.supplier == null) return true;
    return ConfirmDialog.show(
      context,
      title: AppStrings.discardPurchaseItems,
      message: AppStrings.discardPurchaseItemsMessage,
      confirmLabel: AppStrings.discard,
      isDestructive: true,
    );
  }

  Future<void> _showBatchSoldDialog() {
    return ConfirmDialog.info(
      context,
      title: AppStrings.cannotModifyPurchaseTitle,
      message: AppStrings.cannotModifyPurchaseMessage,
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = ref.read(purchaseFormControllerProvider);
    if (!state.canSave) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.confirmPurchase,
      message:
          '${AppStrings.confirmPurchaseMessage}\n\n'
          '${state.supplier?.name ?? ''}\n'
          '${AppStrings.grandTotal}: '
          '${CurrencyFormatter.format(state.totalAmount)}\n'
          '${AppStrings.paidAmount}: '
          '${CurrencyFormatter.format(state.paidAmount)}',
      confirmLabel: AppStrings.savePurchase,
    );
    if (!confirmed || !mounted) return;

    try {
      final purchase =
          await ref.read(purchaseFormControllerProvider.notifier).submit();
      if (!mounted || purchase == null) return;
      invalidateAfterPurchaseMutation(
        ref,
        purchaseId: purchase.id,
        supplierId: purchase.supplierId,
      );
      AppSnackbar.success(context, AppStrings.purchaseSaved);
      if (widget.isEditing) {
        context.pop();
      } else {
        context.pushReplacement('/purchases/${purchase.id}');
      }
    } on BusinessException catch (e) {
      if (!mounted) return;
      if (e.code == BusinessException.batchAlreadySold) {
        await _showBatchSoldDialog();
        return;
      }
      AppSnackbar.showErrorFromException(context, e);
    } on AppException catch (e) {
      if (!mounted) return;
      AppSnackbar.showErrorFromException(context, e);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, AppStrings.unknownError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(purchaseFormControllerProvider);
    final title =
        widget.isEditing ? AppStrings.editPurchase : AppStrings.newPurchase;

    if (state.isLoading) {
      return Scaffold(
        appBar: GradientAppBar(title: Text(title)),
        body: const LoadingView(),
      );
    }

    if (state.loadError != null) {
      return Scaffold(
        appBar: GradientAppBar(title: Text(title)),
        body: ErrorState(
          message: state.loadError!,
          onRetry: widget.purchaseId == null
              ? null
              : () => ref
                  .read(purchaseFormControllerProvider.notifier)
                  .loadForEdit(widget.purchaseId!),
        ),
      );
    }

    return PopScope(
      canPop: !state.hasItems && state.supplier == null,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await _onWillPop();
        if (ok && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: GradientAppBar(title: Text(title)),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const PurchaseSupplierSection(),
                const SizedBox(height: AppSpacing.md),
                DatePickerField(
                  value: state.purchaseDate,
                  label: AppStrings.purchaseDate,
                  onChanged: (date) => ref
                      .read(purchaseFormControllerProvider.notifier)
                      .setPurchaseDate(date),
                ),
                const SizedBox(height: AppSpacing.md),
                const PurchaseItemsSection(),
                const SizedBox(height: AppSpacing.md),
                const PurchasePaymentSection(),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
        bottomNavigationBar: StickyBottomBar(
          buttonLabel: AppStrings.savePurchase,
          total: state.hasItems ? state.totalAmount : 0,
          isLoading: state.isSubmitting,
          onPressed: state.canSave ? _save : null,
        ),
      ),
    );
  }
}
