import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/hero_card.dart';

/// Home hero (prototype `home` first card): greeting, today's sales,
/// footer line and the 7-day lime sparkline.
class DashboardHeroCard extends StatelessWidget {
  const DashboardHeroCard({
    super.key,
    required this.greeting,
    required this.label,
    required this.value,
    required this.footer,
    this.trend,
    this.onTap,
  });

  final String greeting;
  final String label;
  final num value;
  final String footer;

  /// Seven daily values, oldest first. Hidden when null.
  final List<double>? trend;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return HeroCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeroLabel(greeting),
          const SizedBox(height: 10),
          HeroLabel(label),
          HeroValue(amount: value, fontSize: 36),
          HeroLabel(footer),
          if (trend != null) ...[
            const SizedBox(height: 12),
            _Sparkline(values: trend!),
          ],
        ],
      ),
    );
  }
}

/// Seven lime bars that grow from the bottom, staggered by 50ms
/// (prototype `.spark i` with `@keyframes grow`).
class _Sparkline extends StatelessWidget {
  const _Sparkline({required this.values});

  final List<double> values;

  static const double height = 44;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    final max = values.fold<double>(0, (m, v) => v > m ? v : m);
    return Semantics(
      label: '7-day sales trend',
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _GrowBar(
                  // Empty days keep a small stub so the row reads as a chart.
                  fraction: max <= 0 ? 0.08 : (values[i] / max).clamp(0.08, 1),
                  delay: reduce ? 0 : i * 50,
                  animate: !reduce,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GrowBar extends StatelessWidget {
  const _GrowBar({
    required this.fraction,
    required this.delay,
    required this.animate,
  });

  final double fraction;
  final int delay;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final bar = Container(
      height: _Sparkline.height * fraction,
      decoration: BoxDecoration(
        color: AppColors.lime.withValues(alpha: 0.9),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
    if (!animate) return bar;
    final total = 700 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(
        delay / total,
        1,
        curve: const Cubic(0.2, 0.8, 0.2, 1),
      ),
      child: bar,
      builder: (context, t, child) => Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.diagonal3Values(1, t, 1),
        child: child,
      ),
    );
  }
}
