import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/number_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_field.dart';
import '../sale_form_controller.dart';

class SaleSummaryCard extends ConsumerStatefulWidget {
  const SaleSummaryCard({super.key});

  @override
  ConsumerState<SaleSummaryCard> createState() => _SaleSummaryCardState();
}

class _SaleSummaryCardState extends ConsumerState<SaleSummaryCard> {
  late final TextEditingController _discountController;
  bool _discountFocused = false;

  @override
  void initState() {
    super.initState();
    final discount = ref.read(saleFormControllerProvider).discount;
    _discountController = TextEditingController(text: _moneyText(discount));
  }

  @override
  void dispose() {
    _discountController.dispose();
    super.dispose();
  }

  String _moneyText(double value) {
    final rounded = NumberUtils.roundMoney(value);
    if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
    return rounded.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(saleFormControllerProvider);
    final theme = Theme.of(context);

    ref.listen(saleFormControllerProvider, (prev, next) {
      if (_discountFocused) return;
      if (prev?.discount == next.discount) return;
      final text = _moneyText(next.discount);
      if (_discountController.text != text) {
        _discountController.text = text;
      }
    });

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _row(
            context,
            AppStrings.subtotal,
            AmountText(amount: state.subtotal, colorBySign: false),
          ),
          const SizedBox(height: AppSpacing.sm),
          Focus(
            onFocusChange: (hasFocus) {
              _discountFocused = hasFocus;
              if (!hasFocus) {
                final parsed =
                    double.tryParse(_discountController.text.trim()) ?? 0;
                ref
                    .read(saleFormControllerProvider.notifier)
                    .setDiscount(parsed);
              }
            },
            child: MoneyField(
              controller: _discountController,
              label: AppStrings.discount,
              allowZero: true,
              textInputAction: TextInputAction.next,
              validator: Validators.discount(state.subtotal),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _row(
            context,
            AppStrings.grandTotal,
            AmountText(
              amount: state.totalAmount,
              emphasize: true,
              colorBySign: false,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: () => ref
                .read(saleFormControllerProvider.notifier)
                .toggleProfitExpanded(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      state.profitExpanded
                          ? AppStrings.profit
                          : AppStrings.tapToRevealProfit,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Icon(
                    state.profitExpanded
                        ? Icons.expand_less
                        : Icons.expand_more,
                  ),
                ],
              ),
            ),
          ),
          if (state.profitExpanded)
            Align(
              alignment: Alignment.centerRight,
              child: AmountText(amount: state.profit),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, Widget value) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ),
        value,
      ],
    );
  }
}
