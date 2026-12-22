import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';

class ReportLinePoint {
  const ReportLinePoint({
    required this.date,
    required this.value,
  });

  final DateTime date;
  final double value;
}

class ReportLineChart extends StatelessWidget {
  const ReportLineChart({
    super.key,
    required this.points,
    required this.semanticsLabel,
    this.height = 220,
  });

  final List<ReportLinePoint> points;
  final String semanticsLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (points.isEmpty) {
      return Semantics(
        label: '$semanticsLabel. ${AppStrings.noReportData}',
        child: const EmptyState(
          message: AppStrings.noReportData,
          emoji: '📈',
        ),
      );
    }

    final dayFormat = DateFormat('dd MMM');
    final summary = points
        .map(
          (p) =>
              '${dayFormat.format(p.date)}: ${CurrencyFormatter.format(p.value)}',
        )
        .join(', ');
    final maxY = points.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final minY = points.map((e) => e.value).reduce((a, b) => a < b ? a : b);
    final lower = minY < 0 ? minY * 1.1 : 0.0;
    final upper = maxY == 0 ? 1.0 : maxY * 1.2;

    return Semantics(
      label: '$semanticsLabel. $summary',
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.md,
            right: AppSpacing.sm,
          ),
          child: LineChart(
            LineChartData(
              minY: lower,
              maxY: upper,
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touched) => touched.map((spot) {
                    final point = points[spot.x.toInt()];
                    return LineTooltipItem(
                      '${dayFormat.format(point.date)}\n'
                      '${CurrencyFormatter.format(point.value)}',
                      theme.textTheme.labelMedium!,
                    );
                  }).toList(),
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
                    reservedSize: 48,
                    getTitlesWidget: (value, meta) => Text(
                      value >= 1000 || value <= -1000
                          ? '${(value / 1000).toStringAsFixed(0)}k'
                          : value.toStringAsFixed(0),
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= points.length) {
                        return const SizedBox.shrink();
                      }
                      if (points.length > 7 && index % 2 != 0) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        dayFormat.format(points[index].date),
                        style: theme.textTheme.labelSmall,
                      );
                    },
                  ),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: theme.colorScheme.outlineVariant,
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < points.length; i++)
                      FlSpot(i.toDouble(), points[i].value),
                  ],
                  isCurved: true,
                  color: AppColors.primaryLight,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.lime.withValues(alpha: 0.45),
                        AppColors.primaryLight.withValues(alpha: 0.04),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
