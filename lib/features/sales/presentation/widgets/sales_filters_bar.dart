import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/domain/payment_mode.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/payment_mode_selector.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../../../../core/widgets/searchable_select_sheet.dart';
import '../../../customers/domain/models/customer.dart';
import '../../../customers/presentation/customer_providers.dart';
import '../sale_providers.dart';

class SalesFiltersBar extends ConsumerWidget {
  const SalesFiltersBar({super.key});

  Future<void> _pickCustomRange(
    BuildContext context,
    WidgetRef ref,
    SalesListState state,
  ) async {
    final now = DateTime.now();
    final initial = DateTimeRange(
      start: state.from ?? DateTime(now.year, now.month, 1),
      end: state.to ?? now,
    );
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: initial,
    );
    if (picked == null) return;
    ref
        .read(salesListProvider.notifier)
        .setCustomDateRange(picked.start, picked.end);
  }

  Future<void> _pickCustomer(BuildContext context, WidgetRef ref) async {
    final customers =
        await ref.read(customerRepositoryProvider).list(limit: 200);
    if (!context.mounted) return;

    final state = ref.read(salesListProvider);
    Customer? selected;
    if (state.customerId != null) {
      for (final c in customers.items) {
        if (c.id == state.customerId) {
          selected = c;
          break;
        }
      }
    }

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
          Icons.people_outline,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text(AppStrings.allCustomers),
        selected: state.customerId == null,
        trailing: state.customerId == null
            ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
            : null,
        onTap: () {
          Navigator.of(context).pop();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(salesListProvider.notifier).setCustomer();
          });
        },
      ),
    );

    if (!context.mounted || picked == null) return;
    ref
        .read(salesListProvider.notifier)
        .setCustomer(id: picked.id, name: picked.name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(salesListProvider);
    final notifier = ref.read(salesListProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PillChipRow(
            children: [
              for (final preset in [
                SalesDatePreset.today,
                SalesDatePreset.last7Days,
                SalesDatePreset.thisMonth,
                SalesDatePreset.custom,
              ])
                PillChip(
                  label: _dateLabel(preset, state),
                  leading: preset == SalesDatePreset.custom ? '📅' : null,
                  selected: state.datePreset == preset,
                  onTap: () {
                    if (preset == SalesDatePreset.custom) {
                      _pickCustomRange(context, ref, state);
                    } else {
                      notifier.setDatePreset(preset);
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          PillChipRow(
            children: [
              PillChip(
                label: AppStrings.allPaymentModes,
                selected: state.paymentMode == null,
                onTap: () => notifier.setPaymentMode(null),
              ),
              for (final mode in PaymentMode.values)
                PillChip(
                  label: PaymentModeSelector.labelOf(mode),
                  selected: state.paymentMode == mode,
                  onTap: () => notifier.setPaymentMode(
                    state.paymentMode == mode ? null : mode,
                  ),
                ),
              PillChip(
                leading: '👤',
                label: state.customerName?.isNotEmpty == true
                    ? state.customerName!
                    : AppStrings.allCustomers,
                selected: state.customerId != null,
                onTap: () => _pickCustomer(context, ref),
                onDeleted: state.customerId == null
                    ? null
                    : () => notifier.setCustomer(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dateLabel(SalesDatePreset preset, SalesListState state) {
    switch (preset) {
      case SalesDatePreset.today:
        return AppStrings.dateToday;
      case SalesDatePreset.last7Days:
        return AppStrings.dateLast7Days;
      case SalesDatePreset.thisMonth:
        return AppStrings.dateThisMonth;
      case SalesDatePreset.custom:
        if (state.datePreset == SalesDatePreset.custom &&
            state.from != null &&
            state.to != null) {
          return '${DateFormatter.format(state.from!)} – '
              '${DateFormatter.format(state.to!)}';
        }
        return AppStrings.dateCustom;
    }
  }
}
