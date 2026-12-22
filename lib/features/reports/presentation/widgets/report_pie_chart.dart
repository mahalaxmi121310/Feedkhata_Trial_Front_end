import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';

class ReportPieSlice {
  const ReportPieSlice({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class ReportPieChart extends StatelessWidget {
  const ReportPieChart({
    super.key,
    required this.slices,
    required this.semanticsLabel,
    this.height = 220,
  });

  final List<ReportPieSlice> slices;
  final String semanticsLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final positive = slices.where((s) => s.value > 0).toList();
    if (positive.isEmpty) {
      return Semantics(
        label: '$semanticsLabel. ${AppStrings.noReportData}',
        child: const EmptyState(
          message: AppStrings.noReportData,
          emoji: '📊',
        ),
      );
    }

    final total = positive.fold<double>(0, (sum, s) => sum + s.value);
    final summary = positive
        .map((s) => '${s.label}: ${CurrencyFormatter.format(s.value)}')
        .join(', ');

    return Semantics(
      label: '$semanticsLabel. $summary',
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 36,
                sections: [
                  for (final slice in positive)
                    PieChartSectionData(
                      value: slice.value,
                      color: slice.color,
                      title: total == 0
                          ? ''
                          : '${((slice.value / total) * 100).round()}%',
                      titleStyle: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      radius: AppSizes.chartRadius,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              for (final slice in positive)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: AppSizes.chartLegendSwatch,
                      height: AppSizes.chartLegendSwatch,
                      decoration: BoxDecoration(
                        color: slice.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${slice.label}: ${CurrencyFormatter.format(slice.value)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
