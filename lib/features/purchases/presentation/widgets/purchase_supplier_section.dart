import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/searchable_select_sheet.dart';
import '../../../suppliers/domain/models/supplier.dart';
import '../../../suppliers/presentation/supplier_providers.dart';
import '../purchase_form_controller.dart';

class PurchaseSupplierSection extends ConsumerWidget {
  const PurchaseSupplierSection({super.key});

  Future<void> _pickSupplier(BuildContext context, WidgetRef ref) async {
    final suppliers =
        await ref.read(supplierRepositoryProvider).list(limit: 200);
    if (!context.mounted) return;

    final selected = ref.read(purchaseFormControllerProvider).supplier;
    final controller = ref.read(purchaseFormControllerProvider.notifier);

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
    );

    if (!context.mounted || picked == null) return;
    controller.setSupplier(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(purchaseFormControllerProvider);
    final supplier = state.supplier;
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppStrings.selectSupplier, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => _pickSupplier(context, ref),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    supplier?.name ?? AppStrings.selectSupplier,
                    textAlign: TextAlign.start,
                    style: supplier == null
                        ? theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          )
                        : null,
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
          if (supplier == null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.supplierRequired,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ] else if (supplier.payableAmount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.currentPayableLabel(
                CurrencyFormatter.format(supplier.payableAmount),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
