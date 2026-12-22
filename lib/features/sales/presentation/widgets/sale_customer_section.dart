import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/searchable_select_sheet.dart';
import '../../../customers/domain/models/customer.dart';
import '../../../customers/presentation/customer_providers.dart';
import '../sale_form_controller.dart';

class SaleCustomerSection extends ConsumerWidget {
  const SaleCustomerSection({super.key});

  Future<void> _pickCustomer(BuildContext context, WidgetRef ref) async {
    final customers =
        await ref.read(customerRepositoryProvider).list(limit: 200);
    if (!context.mounted) return;

    final selected = ref.read(saleFormControllerProvider).customer;
    final controller = ref.read(saleFormControllerProvider.notifier);

    final picked = await SearchableSelectSheet.show<Customer>(
      context: context,
      title: AppStrings.selectCustomer,
      items: customers.items,
      selected: selected,
      labelOf: (c) => c.name,
      subtitleOf: (c) {
        final parts = <String>[
          if (c.village != null && c.village!.isNotEmpty) c.village!,
          if (c.dueAmount > 0)
            AppStrings.currentDueLabel(CurrencyFormatter.format(c.dueAmount)),
        ];
        return parts.join(' · ');
      },
      listHeader: ListTile(
        leading: Icon(
          Icons.person_outline,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text(AppStrings.walkInCustomer),
        selected: selected == null,
        trailing: selected == null
            ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
            : null,
        onTap: () {
          Navigator.of(context).pop();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            controller.setCustomer(null);
          });
        },
      ),
      actionLabel: AppStrings.addNewCustomer,
      onAction: () => _addCustomer(context, ref),
    );

    if (!context.mounted) return;
    if (picked != null) {
      controller.setCustomer(picked);
    }
  }

  Future<void> _addCustomer(BuildContext context, WidgetRef ref) async {
    final id = await context.push<String>('/more/customers/new?returnId=1');
    if (!context.mounted) return;
    if (id != null && id.isNotEmpty) {
      await ref.read(saleFormControllerProvider.notifier).seedCustomer(id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(saleFormControllerProvider);
    final customer = state.customer;
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppStrings.selectCustomer, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => _pickCustomer(context, ref),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    customer?.name ?? AppStrings.walkInCustomer,
                    textAlign: TextAlign.start,
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
          if (customer != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.currentDueLabel(
                CurrencyFormatter.format(customer.dueAmount),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: customer.dueAmount > 0
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
