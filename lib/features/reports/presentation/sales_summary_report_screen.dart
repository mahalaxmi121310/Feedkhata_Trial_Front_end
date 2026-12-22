import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/domain/payment_mode.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import 'report_pdf_service.dart';
import 'report_providers.dart';
import 'widgets/report_async_body.dart';
import 'widgets/report_pie_chart.dart';
import 'widgets/report_scaffold.dart';
import 'widgets/report_totals_header.dart';

class SalesSummaryReportScreen extends StatelessWidget {
  const SalesSummaryReportScreen({super.key});

  Color _modeColor(PaymentMode mode) => switch (mode) {
        PaymentMode.cash => AppColors.cash,
        PaymentMode.upi => AppColors.upi,
        PaymentMode.credit => AppColors.credit,
      };

  String _modeLabel(PaymentMode mode) => switch (mode) {
        PaymentMode.cash => AppStrings.cash,
        PaymentMode.upi => AppStrings.upi,
        PaymentMode.credit => AppStrings.credit,
      };

  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: AppStrings.salesSummary,
      exportBuilder: (ref, from, to) {
        final report = loadedReportOf(
          ref.read(salesSummaryProvider((from: from, to: to))),
        );
        if (report == null) return null;
        return ReportPdfExportData(
          title: AppStrings.salesSummary,
          summaryRows: [
            ReportPdfSummaryRow(
              label: AppStrings.todaySales,
              value: reportPdfMoney(report.totalSales),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.paidAmount,
              value: reportPdfMoney(report.totalPaid),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.dueAmount,
              value: reportPdfMoney(report.totalDue),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.sales,
              value: '${report.saleCount}',
            ),
          ],
          headers: [
            AppStrings.mode,
            AppStrings.amount,
            AppStrings.count,
          ],
          rows: [
            for (final item in report.byPaymentMode)
              [
                _modeLabel(item.mode),
                reportPdfMoney(item.amount),
                '${item.count}',
              ],
          ],
        );
      },
      bodyBuilder: (context, ref, from, to) {
        final key = (from: from, to: to);
        final async = ref.watch(salesSummaryProvider(key));
        return ReportAsyncBody(
          asyncValue: async,
          onRetry: () => ref.invalidate(salesSummaryProvider(key)),
          builder: (report) => RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(salesSummaryProvider(key)),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                ReportTotalsHeader(
                  items: [
                    ReportTotalItem(
                      label: AppStrings.todaySales,
                      value: report.totalSales,
                    ),
                    ReportTotalItem(
                      label: AppStrings.paidAmount,
                      value: report.totalPaid,
                    ),
                    ReportTotalItem(
                      label: AppStrings.dueAmount,
                      value: report.totalDue,
                    ),
                    ReportTotalItem(
                      label: AppStrings.sales,
                      value: report.saleCount,
                      isCount: true,
                    ),
                  ],
                ),
                const SectionHeader(title: AppStrings.paymentModeBreakdown),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: AppCard(
                    child: ReportPieChart(
                      semanticsLabel: AppStrings.paymentModeBreakdown,
                      slices: [
                        for (final item in report.byPaymentMode)
                          ReportPieSlice(
                            label: _modeLabel(item.mode),
                            value: item.amount,
                            color: _modeColor(item.mode),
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
