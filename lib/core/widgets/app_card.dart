import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'animated_entrance.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.margin,
    this.gradient,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  /// Optional gradient (hero / tinted cards).
  final Gradient? gradient;
  final Color? color;

  static const double radius = 20;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final shape = BorderRadius.circular(radius);

    final card = Container(
      margin: margin ?? EdgeInsets.zero,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? AppColors.cardOf(context)) : null,
        gradient: gradient,
        borderRadius: shape,
        border: dark ? Border.all(color: AppColors.dividerDark) : null,
        boxShadow: gradient == null ? AppColors.cardShadow(context) : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: shape,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.md),
            child: child,
          ),
        ),
      ),
    );

    if (onTap == null) return card;
    return PressScale(child: card);
  }
}
