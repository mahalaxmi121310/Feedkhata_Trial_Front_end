import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';

class ReportBarItem {
  const ReportBarItem({
    required this.label,
    required this.value,
  });

  final String label;
  final double value;
}

/// Bar chart with the prototype's lime → green bars that grow in on first
/// show (`@keyframes grow`, .7s).
class ReportBarChart extends StatelessWidget {
  const ReportBarChart({
    super.key,
    required this.items,
    required this.semanticsLabel,
    this.height = 220,
  });

  final List<ReportBarItem> items;
  final String semanticsLabel;
  final double height;

  static const _barGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [AppColors.primaryLight, AppColors.lime],
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bars = items.where((i) => i.value > 0).toList();
    if (bars.isEmpty) {
      return Semantics(
        label: '$semanticsLabel. ${AppStrings.noReportData}',
        child: const EmptyState(
          message: AppStrings.noReportData,
          emoji: '📊',
        ),
      );
    }

    final maxY = bars.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final summary = bars
        .map((b) => '${b.label}: ${CurrencyFormatter.format(b.value)}')
        .join(', ');
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final animate = !MediaQuery.of(context).disableAnimations;

    return Semantics(
      label: '$semanticsLabel. $summary',
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: animate ? 0 : 1, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, t, _) => BarChart(
              duration: Duration.zero,
              BarChartData(
                maxY: maxY * 1.2,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final item = bars[group.x.toInt()];
                      return BarTooltipItem(
                        '${item.label}\n${CurrencyFormatter.format(item.value)}',
                        theme.textTheme.labelMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (value, meta) => Text(
                        value >= 1000
                            ? '${(value / 1000).toStringAsFixed(0)}k'
                            : value.toStringAsFixed(0),
                        style: labelStyle,
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= bars.length) {
                          return const SizedBox.shrink();
                        }
                        final label = bars[index].label;
                        final short = label.length > 8
                            ? '${label.substring(0, 7)}…'
                            : label;
                        return Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(short, style: labelStyle),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  for (var i = 0; i < bars.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: bars[i].value * _staggered(t, i, bars.length),
                          gradient: _barGradient,
                          width: AppSizes.chartBarWidth,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Per-bar progress so bars start ~50ms apart (prototype stagger).
  static double _staggered(double t, int i, int count) {
    if (t >= 1) return 1;
    final lag = count <= 1 ? 0.0 : (i / count) * 0.3;
    return ((t - lag) / (1 - lag)).clamp(0.0, 1.0);
  }
}
