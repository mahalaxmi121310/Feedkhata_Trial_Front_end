import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/currency_formatter.dart';
import 'animated_entrance.dart';
import 'primary_button.dart';

/// Bottom action bar. With [total] it becomes the prototype's gradient
/// total bar (label, big amount, lime pill button); otherwise a plain card
/// bar with optional [summary] text and a primary button.
class StickyBottomBar extends StatelessWidget {
  const StickyBottomBar({
    super.key,
    required this.buttonLabel,
    required this.onPressed,
    this.summary,
    this.total,
    this.totalLabel = AppStrings.total,
    this.isLoading = false,
    this.buttonIcon,
  });

  final String buttonLabel;
  final VoidCallback? onPressed;
  final String? summary;
  final num? total;
  final String totalLabel;
  final bool isLoading;
  final IconData? buttonIcon;

  @override
  Widget build(BuildContext context) {
    if (total != null) return _buildTotalBar(context);

    final theme = Theme.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final dark = AppColors.isDark(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: dark ? Border.all(color: AppColors.dividerDark) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x26173F32),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md - 2,
          AppSpacing.md,
          AppSpacing.md - 2 + bottomInset,
        ),
        child: Row(
          children: [
            if (summary != null) ...[
              Expanded(
                child: Text(
                  summary!,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              PrimaryButton(
                label: buttonLabel,
                onPressed: onPressed,
                isLoading: isLoading,
                icon: buttonIcon,
                expanded: false,
              ),
            ] else
              Expanded(
                child: PrimaryButton(
                  label: buttonLabel,
                  onPressed: onPressed,
                  isLoading: isLoading,
                  icon: buttonIcon,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalBar(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottomInset),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x470891B2),
              blurRadius: 28,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      totalLabel,
                      style: const TextStyle(
                        color: Color(0xFFE8FFF5),
                        fontSize: 12,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.format(total!),
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _LimeButton(
                label: buttonLabel,
                onPressed: isLoading ? null : onPressed,
                isLoading: isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lime pill on the gradient bar (prototype `.bar .btn` lime variant).
class _LimeButton extends StatelessWidget {
  const _LimeButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  static const _ink = Color(0xFF12261F);

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: PressScale(
        enabled: enabled,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: enabled || isLoading ? 1 : 0.5,
          child: Material(
            color: AppColors.lime,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 112),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: _ink,
                            ),
                          )
                        : Text(
                            label,
                            maxLines: 1,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
