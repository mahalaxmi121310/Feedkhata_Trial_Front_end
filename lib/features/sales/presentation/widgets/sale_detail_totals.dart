import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/payment_mode_chip.dart';
import '../../domain/models/sale.dart';

class SaleDetailTotals extends StatelessWidget {
  const SaleDetailTotals({
    super.key,
    required this.sale,
    required this.profitExpanded,
    required this.onToggleProfit,
  });

  final Sale sale;
  final bool profitExpanded;
  final VoidCallback onToggleProfit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = NumberUtils.roundMoney(sale.dueAmount);

    return AppCard(
      child: Column(
        children: [
          _row(
            context,
            AppStrings.subtotal,
            AmountText(amount: sale.subtotal, colorBySign: false),
          ),
          if (NumberUtils.roundMoney(sale.discount) > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _row(
              context,
              AppStrings.discount,
              Text(CurrencyFormatter.format(sale.discount)),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          _row(
            context,
            AppStrings.grandTotal,
            AmountText(
              amount: sale.totalAmount,
              emphasize: true,
              colorBySign: false,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _row(
            context,
            AppStrings.paidAmount,
            Text(CurrencyFormatter.format(sale.paidAmount)),
          ),
          const SizedBox(height: AppSpacing.sm),
          _row(
            context,
            AppStrings.dueAmount,
            AmountText(amount: due, colorBySign: due > 0),
          ),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: onToggleProfit,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      profitExpanded
                          ? AppStrings.profit
                          : AppStrings.tapToRevealProfit,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Icon(
                    profitExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                ],
              ),
            ),
          ),
          if (profitExpanded)
            Align(
              alignment: Alignment.centerRight,
              child: AmountText(amount: sale.profit),
            ),
          const Divider(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.paymentMode,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              PaymentModeChip(mode: sale.paymentMode),
            ],
          ),
          if (sale.note != null && sale.note!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(AppStrings.note, style: theme.textTheme.labelLarge),
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(sale.note!),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, Widget value) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        value,
      ],
    );
  }
}
