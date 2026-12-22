import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/number_utils.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import 'report_pdf_service.dart';
import 'report_providers.dart';
import 'widgets/report_async_body.dart';
import 'widgets/report_bar_chart.dart';
import 'widgets/report_scaffold.dart';

class TopProductsReportScreen extends StatelessWidget {
  const TopProductsReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: AppStrings.topProducts,
      exportBuilder: (ref, from, to) {
        final report = loadedReportOf(
          ref.read(topProductsProvider((from: from, to: to))),
        );
        if (report == null || report.items.isEmpty) return null;
        return ReportPdfExportData(
          title: AppStrings.topProducts,
          headers: [
            AppStrings.productDetail,
            AppStrings.qtySold,
            AppStrings.revenue,
          ],
          rows: [
            for (final item in report.items)
              [
                item.productName,
                '${NumberUtils.roundQty(item.qtySold)}',
                reportPdfMoney(item.revenue),
              ],
          ],
        );
      },
      bodyBuilder: (context, ref, from, to) {
        final key = (from: from, to: to);
        final async = ref.watch(topProductsProvider(key));
        return ReportAsyncBody(
          asyncValue: async,
          onRetry: () => ref.invalidate(topProductsProvider(key)),
          builder: (report) {
            Future<void> refresh() async {
              ref.invalidate(topProductsProvider(key));
            }

            if (report.items.isEmpty) {
              return RefreshIndicator(
                onRefresh: refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: MediaQuery.sizeOf(context).height *
                          AppSizes.emptyListFraction,
                      child: const EmptyState(message: AppStrings.noReportData),
                    ),
                  ],
                ),
              );
            }
            final theme = Theme.of(context);
            return RefreshIndicator(
              onRefresh: refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SectionHeader(title: AppStrings.topProducts),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: AppCard(
                      child: ReportBarChart(
                        semanticsLabel: AppStrings.topProducts,
                        items: [
                          for (final item in report.items.take(5))
                            ReportBarItem(
                              label: item.productName,
                              value: item.revenue,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < report.items.length; i++)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.sm,
                      ),
                      child: AppCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              child: Text('${i + 1}'),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    report.items[i].productName,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${AppStrings.qtySold}: '
                                    '${NumberUtils.roundQty(report.items[i].qtySold)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AmountText(
                              amount: report.items[i].revenue,
                              colorBySign: false,
                              emphasize: true,
                            ),
                          ],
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
