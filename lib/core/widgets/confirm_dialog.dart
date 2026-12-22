import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'primary_button.dart';

/// Bottom sheet that slides up from the bottom (prototype `.ov .dlg`).
abstract final class ConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = AppStrings.confirm,
    String cancelLabel = AppStrings.cancel,
    bool isDestructive = false,
  }) async {
    final result = await _showSheet<bool>(
      context,
      title: title,
      message: message,
      actions: (context) => [
        PrimaryButton(
          label: confirmLabel,
          destructive: isDestructive,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
      ],
    );
    return result ?? false;
  }

  /// Single-button notice, same bottom-sheet look.
  static Future<void> info(
    BuildContext context, {
    required String title,
    required String message,
    String okLabel = AppStrings.confirm,
  }) {
    return _showSheet<void>(
      context,
      title: title,
      message: message,
      actions: (context) => [
        PrimaryButton(
          label: okLabel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  static Future<T?> _showSheet<T>(
    BuildContext context, {
    required String title,
    required String message,
    required List<Widget> Function(BuildContext context) actions,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: AppColors.cardOf(context),
      barrierColor: const Color(0x77000000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ...actions(context),
              ],
            ),
          ),
        );
      },
    );
  }
}
