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
import '../domain/models/customer.dart';
import 'customer_providers.dart';
import 'widgets/customer_ledger_tab.dart';
import 'widgets/customer_sales_tab.dart';
import 'widgets/receive_payment_sheet.dart';

class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  Future<void> _call(BuildContext context, String? phone) async {
    if (phone == null || phone.isEmpty) return;
    final ok = await PhoneLauncher.call(phone);
    if (!ok && context.mounted) {
      AppSnackbar.error(context, AppStrings.callFailed);
    }
  }

  Future<void> _receivePayment(
    BuildContext context,
    WidgetRef ref,
    Customer customer,
  ) async {
    final due = NumberUtils.roundMoney(customer.dueAmount);
    if (due <= 0) return;

    final success = await ReceivePaymentSheet.show(
      context,
      ref: ref,
      customerId: customer.id,
      dueAmount: due,
    );
    if (success != true || !context.mounted) return;

    invalidateAfterPaymentMutation(ref, customerId: customerId);
    AppSnackbar.success(context, AppStrings.paymentReceived);
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Customer customer,
  ) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppStrings.deleteCustomer,
      message: AppStrings.deleteCustomerMessage,
      confirmLabel: AppStrings.delete,
      isDestructive: true,
    );
    if (!confirmed) return;

    try {
      await ref.read(customerRepositoryProvider).delete(customer.id);
      if (!context.mounted) return;
      ref.invalidate(customersListProvider);
      AppSnackbar.success(context, AppStrings.customerDeleted);
      context.pop();
    } on BusinessException catch (e) {
      if (!context.mounted) return;
      if (e.code == BusinessException.cannotDeleteNonzeroBalance) {
        await ConfirmDialog.info(
          context,
          title: AppStrings.cannotDeleteCustomerTitle,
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
    final async = ref.watch(customerDetailProvider(customerId));

    return async.when(
      loading: () => Scaffold(
        appBar: GradientAppBar(title: const Text(AppStrings.customerDetail)),
        body: const LoadingView(),
      ),
      error: (error, _) => Scaffold(
        appBar: GradientAppBar(title: const Text(AppStrings.customerDetail)),
        body: ErrorState(
          message: error is AppException
              ? error.userMessage
              : AppStrings.somethingWentWrong,
          onRetry: () => ref.invalidate(customerDetailProvider(customerId)),
        ),
      ),
      data: (customer) {
        final due = NumberUtils.roundMoney(customer.dueAmount);
        return PartyDetailView(
          title: AppStrings.customerDetail,
          name: customer.name,
          phone: customer.phone,
          village: customer.village,
          amountLabel: AppStrings.totalDueLabel,
          amount: due,
          primaryLabel: AppStrings.receivePayment,
          onPrimary:
              due > 0 ? () => _receivePayment(context, ref, customer) : null,
          secondaryLabel: AppStrings.newSale,
          onSecondary: () =>
              context.push('/sales/new?customerId=${customer.id}'),
          onCall: () => _call(context, customer.phone),
          onEdit: () => context.push('/more/customers/${customer.id}/edit'),
          editTooltip: AppStrings.editCustomer,
          onDelete: () => _delete(context, ref, customer),
          tabLabels: const [AppStrings.ledger, AppStrings.sales],
          tabViews: [
            CustomerLedgerTab(customerId: customer.id),
            CustomerSalesTab(customerId: customer.id),
          ],
        );
      },
    );
  }
}
