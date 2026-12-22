import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/party_avatar.dart';
import '../../../core/widgets/status_badge.dart';
import '../../products/presentation/widgets/product_qty_label.dart';
import 'report_pdf_service.dart';
import 'report_providers.dart';
import 'widgets/report_async_body.dart';
import 'widgets/report_scaffold.dart';
import 'widgets/report_totals_header.dart';

class LowStockReportScreen extends StatelessWidget {
  const LowStockReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: AppStrings.lowStockReport,
      showDateFilter: false,
      exportBuilder: (ref, from, to) {
        final report = loadedReportOf(ref.read(lowStockReportProvider));
        if (report == null || report.items.isEmpty) return null;
        return ReportPdfExportData(
          title: AppStrings.lowStockReport,
          summaryRows: [
            ReportPdfSummaryRow(
              label: AppStrings.lowStock,
              value: '${report.items.length}',
            ),
          ],
          headers: [
            AppStrings.productDetail,
            AppStrings.stock,
            AppStrings.lowStockLimit,
            AppStrings.status,
          ],
          rows: [
            for (final product in report.items)
              [
                product.name,
                formatProductQty(product.totalStock, product.unit),
                formatProductQty(product.lowStockLimit, product.unit),
                product.totalStock <= 0
                    ? AppStrings.statusOut
                    : AppStrings.statusLow,
              ],
          ],
        );
      },
      bodyBuilder: (context, ref, from, to) {
        final async = ref.watch(lowStockReportProvider);
        return ReportAsyncBody(
          asyncValue: async,
          onRetry: () => ref.invalidate(lowStockReportProvider),
          builder: (report) {
            final theme = Theme.of(context);
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(lowStockReportProvider),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  ReportTotalsHeader(
                    items: [
                      ReportTotalItem(
                        label: AppStrings.lowStock,
                        value: report.items.length,
                        isCount: true,
                      ),
                    ],
                  ),
                  if (report.items.isEmpty)
                    const EmptyState(message: AppStrings.noLowStock, emoji: '✅')
                  else
                    ...report.items.map(
                      (product) => Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          0,
                          AppSpacing.md,
                          AppSpacing.sm,
                        ),
                        child: AppCard(
                          child: Row(
                            children: [
                              PartyAvatar(name: product.name),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      '${formatProductQty(product.totalStock, product.unit)}'
                                      ' · ${AppStrings.lowStockLimit} '
                                      '${formatProductQty(product.lowStockLimit, product.unit)}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              TagPill(
                                text: product.totalStock <= 0
                                    ? AppStrings.statusOut
                                    : AppStrings.statusLow,
                                color: product.totalStock <= 0
                                    ? AppColors.error
                                    : AppColors.warning,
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
