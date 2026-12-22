import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/skeleton.dart';

/// Home loading state: shimmer blocks shaped like the hero, stat grid,
/// quick actions and recent list.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const SkeletonBox(height: 180, radius: 20),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: List.generate(
            4,
            (_) => const SkeletonBox(height: 100, radius: 20),
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          children: [
            Expanded(child: SkeletonBox(height: 84, radius: 18)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 84, radius: 18)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 84, radius: 18)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBox(height: 84, radius: 18)),
          ],
        ),
        const SizedBox(height: 12),
        const SkeletonBox(height: 72),
        const SizedBox(height: 12),
        const SkeletonBox(height: 72),
      ],
    );
  }
}
