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
import '../../../suppliers/domain/models/supplier.dart';
import '../../../suppliers/presentation/supplier_providers.dart';
import '../purchase_providers.dart';

class PurchasesFiltersBar extends ConsumerWidget {
  const PurchasesFiltersBar({super.key});

  Future<void> _pickCustomRange(
    BuildContext context,
    WidgetRef ref,
    PurchasesListState state,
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
        .read(purchasesListProvider.notifier)
        .setCustomDateRange(picked.start, picked.end);
  }

  Future<void> _pickSupplier(BuildContext context, WidgetRef ref) async {
    final suppliers =
        await ref.read(supplierRepositoryProvider).list(limit: 200);
    if (!context.mounted) return;

    final state = ref.read(purchasesListProvider);
    Supplier? selected;
    if (state.supplierId != null) {
      for (final s in suppliers.items) {
        if (s.id == state.supplierId) {
          selected = s;
          break;
        }
      }
    }

    final picked = await SearchableSelectSheet.show<Supplier>(
      context: context,
      title: AppStrings.selectSupplier,
      items: suppliers.items,
      selected: selected,
      labelOf: (s) => s.name,
      subtitleOf: (s) {
        final parts = <String>[
          if (s.village != null && s.village!.isNotEmpty) s.village!,
          if (s.payableAmount > 0)
            AppStrings.currentPayableLabel(
              CurrencyFormatter.format(s.payableAmount),
            ),
        ];
        return parts.join(' · ');
      },
      listHeader: ListTile(
        leading: Icon(
          Icons.local_shipping_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text(AppStrings.allSuppliers),
        selected: state.supplierId == null,
        trailing: state.supplierId == null
            ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
            : null,
        onTap: () {
          Navigator.of(context).pop();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(purchasesListProvider.notifier).setSupplier();
          });
        },
      ),
    );

    if (!context.mounted || picked == null) return;
    ref
        .read(purchasesListProvider.notifier)
        .setSupplier(id: picked.id, name: picked.name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(purchasesListProvider);
    final notifier = ref.read(purchasesListProvider.notifier);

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
                PurchasesDatePreset.today,
                PurchasesDatePreset.last7Days,
                PurchasesDatePreset.thisMonth,
                PurchasesDatePreset.custom,
              ])
                PillChip(
                  label: _dateLabel(preset, state),
                  leading: preset == PurchasesDatePreset.custom ? '📅' : null,
                  selected: state.datePreset == preset,
                  onTap: () {
                    if (preset == PurchasesDatePreset.custom) {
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
                leading: '🚚',
                label: state.supplierName?.isNotEmpty == true
                    ? state.supplierName!
                    : AppStrings.allSuppliers,
                selected: state.supplierId != null,
                onTap: () => _pickSupplier(context, ref),
                onDeleted: state.supplierId == null
                    ? null
                    : () => notifier.setSupplier(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _dateLabel(PurchasesDatePreset preset, PurchasesListState state) {
    switch (preset) {
      case PurchasesDatePreset.today:
        return AppStrings.dateToday;
      case PurchasesDatePreset.last7Days:
        return AppStrings.dateLast7Days;
      case PurchasesDatePreset.thisMonth:
        return AppStrings.dateThisMonth;
      case PurchasesDatePreset.custom:
        if (state.datePreset == PurchasesDatePreset.custom &&
            state.from != null &&
            state.to != null) {
          return '${DateFormatter.format(state.from!)} – '
              '${DateFormatter.format(state.to!)}';
        }
        return AppStrings.dateCustom;
    }
  }
}
