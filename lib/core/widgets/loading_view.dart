import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';
import 'skeleton.dart';

/// Shimmer skeleton loading state (prototype `.sk`).
class LoadingView extends StatelessWidget {
  const LoadingView({
    super.key,
    this.message = AppStrings.loading,
  });

  /// Read out by screen readers; the skeleton itself is decorative.
  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: message,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.hasBoundedHeight) {
            final rows = ((constraints.maxHeight - AppSpacing.md) / 84)
                .floor()
                .clamp(1, 8);
            return SkeletonList(count: rows);
          }
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                SkeletonBox(height: 72),
                SizedBox(height: 12),
                SkeletonBox(height: 72),
                SizedBox(height: 12),
                SkeletonBox(height: 72),
              ],
            ),
          );
        },
      ),
    );
  }
}
