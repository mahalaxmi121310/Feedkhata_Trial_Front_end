import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';
import 'animated_entrance.dart';

/// Centered empty state (prototype `.center .ic`): a 44px emoji (or icon),
/// the message and an optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.message = AppStrings.noData,
    this.icon = Icons.inbox_outlined,
    this.emoji,
    this.action,
  });

  final String message;
  final IconData icon;

  /// Shown instead of [icon] when set.
  final String? emoji;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xl,
        ),
        child: AnimatedEntrance(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (emoji != null)
                Text(emoji!, style: const TextStyle(fontSize: 44))
              else
                Icon(icon, size: 44, color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.md),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
