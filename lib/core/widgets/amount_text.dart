import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/currency_formatter.dart';

class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.amount,
    this.style,
    this.color,
    this.emphasize = false,
    this.colorBySign = true,
  });

  final num amount;
  final TextStyle? style;
  final Color? color;
  final bool emphasize;

  /// When true (default), negative amounts are red and positive are green.
  final bool colorBySign;

  Color? _resolveColor() {
    if (color != null) return color;
    if (!colorBySign) return null;
    if (amount < 0) return AppColors.error;
    if (amount > 0) return AppColors.success;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = emphasize
        ? theme.textTheme.titleMedium
        : theme.textTheme.bodyLarge;

    return Text(
      CurrencyFormatter.format(amount),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (style ?? base)?.copyWith(
        color: _resolveColor(),
        fontFeatures: const [FontFeature.tabularFigures()],
        fontWeight: emphasize ? FontWeight.w700 : null,
      ),
    );
  }
}
