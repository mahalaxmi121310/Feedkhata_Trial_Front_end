import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/number_utils.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import 'report_pdf_service.dart';
import 'report_providers.dart';
import 'widgets/report_async_body.dart';
import 'widgets/report_scaffold.dart';
import 'widgets/report_totals_header.dart';

class StockValuationReportScreen extends StatelessWidget {
  const StockValuationReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: AppStrings.stockValuation,
      showDateFilter: false,
      exportBuilder: (ref, from, to) {
        final report = loadedReportOf(ref.read(stockValuationProvider));
        if (report == null || report.items.isEmpty) return null;
        return ReportPdfExportData(
          title: AppStrings.stockValuation,
          summaryRows: [
            ReportPdfSummaryRow(
              label: AppStrings.grandTotal,
              value: reportPdfMoney(report.totalValue),
            ),
          ],
          headers: [
            AppStrings.productDetail,
            AppStrings.qty,
            AppStrings.unitValue,
            AppStrings.total,
          ],
          rows: [
            for (final item in report.items)
              [
                item.productName,
                '${NumberUtils.roundQty(item.qty)}',
                reportPdfMoney(item.unitValue),
                reportPdfMoney(item.totalValue),
              ],
          ],
        );
      },
      bodyBuilder: (context, ref, from, to) {
        final async = ref.watch(stockValuationProvider);
        return ReportAsyncBody(
          asyncValue: async,
          onRetry: () => ref.invalidate(stockValuationProvider),
          builder: (report) {
            final theme = Theme.of(context);
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(stockValuationProvider),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  ReportTotalsHeader(
                    items: [
                      ReportTotalItem(
                        label: AppStrings.grandTotal,
                        value: report.totalValue,
                      ),
                    ],
                  ),
                  if (report.items.isEmpty)
                    const EmptyState(message: AppStrings.noStockValue)
                  else
                    ...report.items.map(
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
                                      item.productName,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    Text(
                                      AppStrings.qtyAvgUnitValue(
                                        '${NumberUtils.roundQty(item.qty)}',
                                        CurrencyFormatter.format(
                                          item.unitValue,
                                        ),
                                      ),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              AmountText(
                                amount: item.totalValue,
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
            );
          },
        );
      },
    );
  }
}
