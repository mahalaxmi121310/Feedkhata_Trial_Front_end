import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import 'report_pdf_service.dart';
import 'report_providers.dart';
import 'widgets/report_async_body.dart';
import 'widgets/report_bar_chart.dart';
import 'widgets/report_scaffold.dart';
import 'widgets/report_totals_header.dart';

class PurchaseSummaryReportScreen extends StatelessWidget {
  const PurchaseSummaryReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: AppStrings.purchaseSummary,
      exportBuilder: (ref, from, to) {
        final report = loadedReportOf(
          ref.read(purchaseSummaryProvider((from: from, to: to))),
        );
        if (report == null) return null;
        return ReportPdfExportData(
          title: AppStrings.purchaseSummary,
          summaryRows: [
            ReportPdfSummaryRow(
              label: AppStrings.purchaseSummary,
              value: reportPdfMoney(report.totalPurchases),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.paidAmount,
              value: reportPdfMoney(report.totalPaid),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.payableAmount,
              value: reportPdfMoney(report.totalPayable),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.purchases,
              value: '${report.purchaseCount}',
            ),
          ],
          headers: [
            AppStrings.supplierDetail,
            AppStrings.purchases,
            AppStrings.amount,
          ],
          rows: [
            for (final item in report.bySupplier)
              [
                item.supplierName,
                '${item.purchaseCount}',
                reportPdfMoney(item.amount),
              ],
          ],
        );
      },
      bodyBuilder: (context, ref, from, to) {
        final key = (from: from, to: to);
        final async = ref.watch(purchaseSummaryProvider(key));
        return ReportAsyncBody(
          asyncValue: async,
          onRetry: () => ref.invalidate(purchaseSummaryProvider(key)),
          builder: (report) => RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(purchaseSummaryProvider(key)),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                ReportTotalsHeader(
                  items: [
                    ReportTotalItem(
                      label: AppStrings.purchaseSummary,
                      value: report.totalPurchases,
                    ),
                    ReportTotalItem(
                      label: AppStrings.paidAmount,
                      value: report.totalPaid,
                    ),
                    ReportTotalItem(
                      label: AppStrings.payableAmount,
                      value: report.totalPayable,
                    ),
                    ReportTotalItem(
                      label: AppStrings.purchases,
                      value: report.purchaseCount,
                      isCount: true,
                    ),
                  ],
                ),
                const SectionHeader(title: AppStrings.supplierBreakdown),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: AppCard(
                    child: ReportBarChart(
                      semanticsLabel: AppStrings.supplierBreakdown,
                      items: [
                        for (final item in report.bySupplier.take(5))
                          ReportBarItem(
                            label: item.supplierName,
                            value: item.amount,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (report.bySupplier.isEmpty)
                  const EmptyState(message: AppStrings.noReportData)
                else
                  ...report.bySupplier.map(
                    (item) => Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.sm,
                      ),
                      child: AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.supplierName,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  Text(
                                    AppStrings.purchaseCountLabel(
                                      item.purchaseCount,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            AmountText(
                              amount: item.amount,
                              colorBySign: false,
                              emphasize: true,
                            ),
                          ],
                        ),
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
