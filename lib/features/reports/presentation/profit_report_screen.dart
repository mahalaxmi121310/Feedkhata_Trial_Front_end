import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import 'report_pdf_service.dart';
import 'report_providers.dart';
import 'widgets/report_async_body.dart';
import 'widgets/report_line_chart.dart';
import 'widgets/report_scaffold.dart';
import 'widgets/report_totals_header.dart';

class ProfitReportScreen extends StatelessWidget {
  const ProfitReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: AppStrings.profitReport,
      exportBuilder: (ref, from, to) {
        final report = loadedReportOf(
          ref.read(profitReportProvider((from: from, to: to))),
        );
        if (report == null) return null;
        return ReportPdfExportData(
          title: AppStrings.profitReport,
          summaryRows: [
            ReportPdfSummaryRow(
              label: AppStrings.revenue,
              value: reportPdfMoney(report.totalRevenue),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.cost,
              value: reportPdfMoney(report.totalCost),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.totalDiscount,
              value: reportPdfMoney(report.totalDiscount),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.netProfit,
              value: reportPdfMoney(report.totalProfit),
            ),
          ],
          headers: [
            AppStrings.date,
            AppStrings.revenue,
            AppStrings.cost,
            AppStrings.totalDiscount,
            AppStrings.profit,
          ],
          rows: [
            for (final point in report.daily)
              [
                DateFormatter.format(point.date),
                reportPdfMoney(point.revenue),
                reportPdfMoney(point.cost),
                reportPdfMoney(point.discount),
                reportPdfMoney(point.profit),
              ],
          ],
        );
      },
      bodyBuilder: (context, ref, from, to) {
        final key = (from: from, to: to);
        final async = ref.watch(profitReportProvider(key));
        return ReportAsyncBody(
          asyncValue: async,
          onRetry: () => ref.invalidate(profitReportProvider(key)),
          builder: (report) => RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(profitReportProvider(key)),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                ReportTotalsHeader(
                  items: [
                    ReportTotalItem(
                      label: AppStrings.revenue,
                      value: report.totalRevenue,
                    ),
                    ReportTotalItem(
                      label: AppStrings.cost,
                      value: report.totalCost,
                    ),
                    ReportTotalItem(
                      label: AppStrings.totalDiscount,
                      value: report.totalDiscount,
                    ),
                    ReportTotalItem(
                      label: AppStrings.netProfit,
                      value: report.totalProfit,
                    ),
                  ],
                ),
                const SectionHeader(title: AppStrings.profitByDay),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: AppCard(
                    child: ReportLineChart(
                      semanticsLabel: AppStrings.profitByDay,
                      points: [
                        for (final point in report.daily)
                          ReportLinePoint(
                            date: point.date,
                            value: point.profit,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        );
      },
    );
  }
}
