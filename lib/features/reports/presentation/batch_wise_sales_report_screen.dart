import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/number_utils.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/models/batch_wise_sales_report.dart';
import 'report_pdf_service.dart';
import 'report_providers.dart';
import 'widgets/report_async_body.dart';
import 'widgets/report_scaffold.dart';

class BatchWiseSalesReportScreen extends StatelessWidget {
  const BatchWiseSalesReportScreen({super.key});

  Map<String, List<BatchWiseSalesItem>> _groupByProduct(
    List<BatchWiseSalesItem> items,
  ) {
    final map = <String, List<BatchWiseSalesItem>>{};
    for (final item in items) {
      map.putIfAbsent(item.productId, () => []).add(item);
    }
    for (final list in map.values) {
      list.sort((a, b) => b.revenue.compareTo(a.revenue));
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: AppStrings.batchWiseSales,
      exportBuilder: (ref, from, to) {
        final report = loadedReportOf(
          ref.read(batchWiseSalesProvider((from: from, to: to))),
        );
        if (report == null || report.items.isEmpty) return null;
        return ReportPdfExportData(
          title: AppStrings.batchWiseSales,
          headers: [
            AppStrings.productDetail,
            AppStrings.batch,
            AppStrings.qtySold,
            AppStrings.revenue,
            AppStrings.profit,
          ],
          rows: [
            for (final item in report.items)
              [
                item.productName ?? item.productId,
                item.batchId,
                '${NumberUtils.roundQty(item.qtySold)}',
                reportPdfMoney(item.revenue),
                reportPdfMoney(item.profit),
              ],
          ],
        );
      },
      bodyBuilder: (context, ref, from, to) {
        final key = (from: from, to: to);
        final async = ref.watch(batchWiseSalesProvider(key));
        return ReportAsyncBody(
          asyncValue: async,
          onRetry: () => ref.invalidate(batchWiseSalesProvider(key)),
          builder: (report) {
            Future<void> refresh() async {
              ref.invalidate(batchWiseSalesProvider(key));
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
                      child: const EmptyState(message: AppStrings.noBatchSales),
                    ),
                  ],
                ),
              );
            }
            final grouped = _groupByProduct(report.items);
            final theme = Theme.of(context);

            return RefreshIndicator(
              onRefresh: refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  for (final entry in grouped.entries) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.sm,
                      ),
                      child: Text(
                        entry.value.first.productName ?? entry.key,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    ...entry.value.map(
                      (item) => Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          0,
                          AppSpacing.md,
                          AppSpacing.sm,
                        ),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.batchLabel(item.batchId),
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${AppStrings.qtySold}: '
                                      '${NumberUtils.roundQty(item.qtySold)}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ),
                                  AmountText(
                                    amount: item.revenue,
                                    colorBySign: false,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      AppStrings.profit,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  AmountText(amount: item.profit),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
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
