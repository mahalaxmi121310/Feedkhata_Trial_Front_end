import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/list_row.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/payment_mode_chip.dart';
import '../customer_providers.dart';

class CustomerSalesTab extends ConsumerWidget {
  const CustomerSalesTab({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(customerSalesProvider(customerId));

    return async.when(
      loading: () => const LoadingView(),
      error: (error, _) => ErrorState(
        message: error is AppException
            ? error.userMessage
            : AppStrings.somethingWentWrong,
        onRetry: () {
          ref.invalidate(customerDetailProvider(customerId));
          ref.invalidate(customerSalesProvider(customerId));
        },
      ),
      data: (sales) {
        Future<void> refresh() async {
          ref.invalidate(customerDetailProvider(customerId));
          ref.invalidate(customerSalesProvider(customerId));
          await Future.wait([
            ref.read(customerDetailProvider(customerId).future),
            ref.read(customerSalesProvider(customerId).future),
          ]);
        }

        if (sales.isEmpty) {
          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height *
                      AppSizes.emptyListFraction,
                  child: const EmptyState(
                    message: AppStrings.noSalesForCustomer,
                    emoji: '🧾',
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: sales.length,
            itemBuilder: (context, index) {
              final sale = sales[index];
              return GroupedRow(
                isFirst: index == 0,
                isLast: index == sales.length - 1,
                child: ListRow(
                  title: sale.invoiceNo,
                  subtitle: sale.saleDate != null
                      ? DateFormatter.format(sale.saleDate!)
                      : AppStrings.emDash,
                  trailingText: CurrencyFormatter.format(sale.totalAmount),
                  trailingTag: PaymentModeChip(mode: sale.paymentMode),
                  onTap: () => context.push('/sales/${sale.id}'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
