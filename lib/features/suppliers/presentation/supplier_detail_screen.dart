import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/number_utils.dart';
import '../../../core/utils/phone_launcher.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/party_detail_view.dart';
import '../../payments/presentation/payment_providers.dart';
import '../domain/models/supplier.dart';
import 'supplier_providers.dart';
import 'widgets/pay_supplier_sheet.dart';
import 'widgets/supplier_ledger_tab.dart';
import 'widgets/supplier_purchases_tab.dart';

class SupplierDetailScreen extends ConsumerWidget {
  const SupplierDetailScreen({super.key, required this.supplierId});

  final String supplierId;

  Future<void> _call(BuildContext context, String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final ok = await PhoneLauncher.call(phone);
    if (!ok && context.mounted) {
      AppSnackbar.error(context, AppStrings.callFailed);
    }
  }

  Future<void> _paySupplier(
    BuildContext context,
    WidgetRef ref,
    Supplier supplier,
  ) async {
    final payable = NumberUtils.roundMoney(supplier.payableAmount);
    if (payable <= 0) return;

    final success = await PaySupplierSheet.show(
      context,
      ref: ref,
      supplierId: supplier.id,
      payableAmount: payable,
    );
    if (success != true || !context.mounted) return;

    invalidateAfterPaymentMutation(ref, supplierId: supplierId);
    AppSnackbar.success(context, AppStrings.paymentPaid);
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Supplier supplier,
  ) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.deleteSupplier,
      message: AppStrings.deleteSupplierMessage,
      confirmLabel: AppStrings.delete,
      isDestructive: true,
    );
    if (!confirmed) return;

    try {
      await ref.read(supplierRepositoryProvider).delete(supplier.id);
      if (!context.mounted) return;
      ref.invalidate(suppliersListProvider);
      AppSnackbar.success(context, AppStrings.supplierDeleted);
      context.pop();
    } on BusinessException catch (e) {
      if (!context.mounted) return;
      if (e.code == BusinessException.cannotDeleteNonzeroBalance) {
        await ConfirmDialog.info(
          context,
          title: AppStrings.cannotDeleteSupplierTitle,
          message: AppStrings.cannotDeleteNonzeroBalance,
        );
        return;
      }
      AppSnackbar.showErrorFromException(context, e);
    } on AppException catch (e) {
      if (!context.mounted) return;
      AppSnackbar.showErrorFromException(context, e);
    } catch (_) {
      if (!context.mounted) return;
      AppSnackbar.error(context, AppStrings.unknownError);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(supplierDetailProvider(supplierId));

    return async.when(
      loading: () => Scaffold(
        appBar: GradientAppBar(title: const Text(AppStrings.supplierDetail)),
        body: const LoadingView(),
      ),
      error: (error, _) => Scaffold(
        appBar: GradientAppBar(title: const Text(AppStrings.supplierDetail)),
        body: ErrorState(
          message: error is AppException
              ? error.userMessage
              : AppStrings.somethingWentWrong,
          onRetry: () => ref.invalidate(supplierDetailProvider(supplierId)),
        ),
      ),
      data: (supplier) {
        final payable = NumberUtils.roundMoney(supplier.payableAmount);
        return PartyDetailView(
          title: AppStrings.supplierDetail,
          name: supplier.name,
          phone: supplier.phone,
          village: supplier.village,
          amountLabel: AppStrings.totalPayableLabel,
          amount: payable,
          primaryLabel: AppStrings.paySupplier,
          onPrimary:
              payable > 0 ? () => _paySupplier(context, ref, supplier) : null,
          secondaryLabel: AppStrings.newPurchase,
          onSecondary: () =>
              context.push('/purchases/new?supplierId=${supplier.id}'),
          onCall: () => _call(context, supplier.phone),
          onEdit: () => context.push('/more/suppliers/${supplier.id}/edit'),
          editTooltip: AppStrings.editSupplier,
          onDelete: () => _delete(context, ref, supplier),
          tabLabels: const [AppStrings.ledger, AppStrings.purchases],
          tabViews: [
            SupplierLedgerTab(supplierId: supplier.id),
            SupplierPurchasesTab(supplierId: supplier.id),
          ],
        );
      },
    );
  }
}
