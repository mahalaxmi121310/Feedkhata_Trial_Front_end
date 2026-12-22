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
import 'widgets/report_scaffold.dart';
import 'widgets/report_totals_header.dart';

class DuesReportScreen extends StatelessWidget {
  const DuesReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: AppStrings.duesReport,
      showDateFilter: false,
      exportBuilder: (ref, from, to) {
        final report = loadedReportOf(ref.read(duesReportProvider));
        if (report == null || report.items.isEmpty) return null;
        return ReportPdfExportData(
          title: AppStrings.duesReport,
          summaryRows: [
            ReportPdfSummaryRow(
              label: AppStrings.customerDues,
              value: reportPdfMoney(report.totalCustomerDues),
            ),
            ReportPdfSummaryRow(
              label: AppStrings.supplierPayables,
              value: reportPdfMoney(report.totalSupplierPayables),
            ),
          ],
          headers: [
            AppStrings.type,
            AppStrings.name,
            AppStrings.amount,
          ],
          rows: [
            for (final item in report.items)
              [
                item.partyType == 'supplier'
                    ? AppStrings.supplierDetail
                    : AppStrings.customerDetail,
                item.partyName,
                reportPdfMoney(item.amount),
              ],
          ],
        );
      },
      bodyBuilder: (context, ref, from, to) {
        final async = ref.watch(duesReportProvider);
        return ReportAsyncBody(
          asyncValue: async,
          onRetry: () => ref.invalidate(duesReportProvider),
          builder: (report) {
            final customers = report.items
                .where((e) => e.partyType != 'supplier')
                .toList()
              ..sort((a, b) => b.amount.compareTo(a.amount));
            final suppliers = report.items
                .where((e) => e.partyType == 'supplier')
                .toList()
              ..sort((a, b) => b.amount.compareTo(a.amount));
            final theme = Theme.of(context);

            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(duesReportProvider),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  ReportTotalsHeader(
                    items: [
                      ReportTotalItem(
                        label: AppStrings.customerDues,
                        value: report.totalCustomerDues,
                      ),
                      ReportTotalItem(
                        label: AppStrings.supplierPayables,
                        value: report.totalSupplierPayables,
                      ),
                    ],
                  ),
                  const SectionHeader(title: AppStrings.customerDues),
                  if (customers.isEmpty)
                    const EmptyState(message: AppStrings.noDues)
                  else
                    ...customers.map(
                      (item) => _DuePartyCard(
                        name: item.partyName,
                        amount: item.amount,
                        titleStyle: theme.textTheme.titleSmall,
                      ),
                    ),
                  const SectionHeader(title: AppStrings.supplierPayables),
                  if (suppliers.isEmpty)
                    const EmptyState(message: AppStrings.noPayables)
                  else
                    ...suppliers.map(
                      (item) => _DuePartyCard(
                        name: item.partyName,
                        amount: item.amount,
                        titleStyle: theme.textTheme.titleSmall,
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

class _DuePartyCard extends StatelessWidget {
  const _DuePartyCard({
    required this.name,
    required this.amount,
    required this.titleStyle,
  });

  final String name;
  final double amount;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: AppCard(
        child: Row(
          children: [
            Expanded(child: Text(name, style: titleStyle)),
            AmountText(amount: amount, emphasize: true),
          ],
        ),
      ),
    );
  }
}
