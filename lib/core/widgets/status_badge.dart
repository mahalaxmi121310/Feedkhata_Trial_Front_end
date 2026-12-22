import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum StatusBadgeKind { due, paid, lowStock, voided, inactive, rateChanged }

/// Small tinted tag (prototype `.tag` with `.t-g/.t-r/.t-a/.t-b`).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.kind,
    this.label,
  });

  final StatusBadgeKind kind;

  /// Overrides the default text, e.g. "Due ₹2,400".
  final String? label;

  String get _label => switch (kind) {
        StatusBadgeKind.due => AppStrings.statusDue,
        StatusBadgeKind.paid => AppStrings.statusPaid,
        StatusBadgeKind.lowStock => AppStrings.statusLowStock,
        StatusBadgeKind.voided => AppStrings.statusVoided,
        StatusBadgeKind.inactive => AppStrings.statusInactive,
        StatusBadgeKind.rateChanged => AppStrings.rateChanged,
      };

  Color get _color => switch (kind) {
        StatusBadgeKind.due => AppColors.error,
        StatusBadgeKind.paid => const Color(0xFF1D6B45),
        StatusBadgeKind.lowStock => AppColors.warning,
        StatusBadgeKind.voided => AppColors.error,
        StatusBadgeKind.inactive => AppColors.secondary,
        StatusBadgeKind.rateChanged => AppColors.info,
      };

  @override
  Widget build(BuildContext context) {
    return TagPill(text: label ?? _label, color: _color);
  }
}

/// Generic `.tag` pill in the given colour.
class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: dark ? 0.22 : 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: dark && color == const Color(0xFF1D6B45)
              ? AppColors.primaryLight
              : color,
        ),
      ),
    );
  }
}
