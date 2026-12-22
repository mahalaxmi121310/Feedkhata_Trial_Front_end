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
import '../../../core/widgets/sticky_bottom_bar.dart';
import 'sale_form_controller.dart';
import 'sale_providers.dart';
import 'widgets/sale_customer_section.dart';
import 'widgets/sale_items_section.dart';
import 'widgets/sale_payment_section.dart';
import 'widgets/sale_summary_card.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class NewSaleScreen extends ConsumerStatefulWidget {
  const NewSaleScreen({super.key, this.initialCustomerId});

  final String? initialCustomerId;

  @override
  ConsumerState<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends ConsumerState<NewSaleScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final customerId = widget.initialCustomerId;
    if (customerId != null && customerId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(saleFormControllerProvider.notifier).seedCustomer(customerId);
      });
    }
  }

  Future<bool> _onWillPop() async {
    final state = ref.read(saleFormControllerProvider);
    if (!state.hasItems) return true;
    return ConfirmDialog.show(
      context,
      title: AppStrings.discardSaleItems,
      message: AppStrings.discardSaleItemsMessage,
      confirmLabel: AppStrings.discard,
      isDestructive: true,
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final state = ref.read(saleFormControllerProvider);
    if (!state.canSave) return;

    final customerLabel =
        state.customer?.name ?? AppStrings.walkInCustomer;
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.confirmSale,
      message:
          '${AppStrings.confirmSaleMessage}\n\n'
          '$customerLabel\n'
          '${AppStrings.grandTotal}: '
          '${CurrencyFormatter.format(state.totalAmount)}\n'
          '${AppStrings.paidAmount}: '
          '${CurrencyFormatter.format(state.paidAmount)}',
      confirmLabel: AppStrings.saveSale,
    );
    if (!confirmed || !mounted) return;

    try {
      final sale =
          await ref.read(saleFormControllerProvider.notifier).submit();
      if (!mounted || sale == null) return;
      invalidateAfterSaleMutation(
        ref,
        saleId: sale.id,
        customerId: sale.customerId,
      );
      context.pushReplacement('/sales/new/success/${sale.id}');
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
    final state = ref.watch(saleFormControllerProvider);

    return PopScope(
      canPop: !state.hasItems,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await _onWillPop();
        if (ok && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: GradientAppBar(title: const Text(AppStrings.newSale)),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                const SaleCustomerSection(),
                const SizedBox(height: AppSpacing.md),
                DatePickerField(
                  value: state.saleDate,
                  label: AppStrings.saleDate,
                  onChanged: (date) => ref
                      .read(saleFormControllerProvider.notifier)
                      .setSaleDate(date),
                ),
                const SizedBox(height: AppSpacing.md),
                const SaleItemsSection(),
                const SizedBox(height: AppSpacing.md),
                const SaleSummaryCard(),
                const SizedBox(height: AppSpacing.md),
                const SalePaymentSection(),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
        bottomNavigationBar: StickyBottomBar(
          buttonLabel: AppStrings.saveSale,
          total: state.hasItems ? state.totalAmount : 0,
          isLoading: state.isSubmitting,
          onPressed: state.canSave ? _save : null,
        ),
      ),
    );
  }
}
