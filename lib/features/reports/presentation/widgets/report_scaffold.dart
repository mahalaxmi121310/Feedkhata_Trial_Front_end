import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/gradient_app_bar.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../../../settings/presentation/settings_providers.dart';
import '../report_pdf_service.dart';
import '../report_providers.dart';

typedef ReportExportBuilder = ReportPdfExportData? Function(
  WidgetRef ref,
  DateTime? from,
  DateTime? to,
);

/// Reads loaded provider data without requiring a Riverpod import at call sites.
T? loadedReportOf<T>(AsyncValue<T> async) => async.asData?.value;

/// Payload built by each report screen from already-loaded state.
class ReportPdfExportData {
  const ReportPdfExportData({
    required this.title,
    this.summaryRows,
    required this.headers,
    required this.rows,
  });

  final String title;
  final List<ReportPdfSummaryRow>? summaryRows;
  final List<String> headers;
  final List<List<String>> rows;
}

class ReportScaffold extends ConsumerStatefulWidget {
  const ReportScaffold({
    super.key,
    required this.title,
    required this.bodyBuilder,
    this.exportBuilder,
    this.showDateFilter = true,
  });

  final String title;
  final bool showDateFilter;
  final ReportExportBuilder? exportBuilder;
  final Widget Function(
    BuildContext context,
    WidgetRef ref,
    DateTime? from,
    DateTime? to,
  ) bodyBuilder;

  @override
  ConsumerState<ReportScaffold> createState() => _ReportScaffoldState();
}

class _ReportScaffoldState extends ConsumerState<ReportScaffold> {
  late ReportDatePreset _preset;
  DateTime? _from;
  DateTime? _to;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _preset = ReportDatePreset.thisMonth;
    final range = reportDateRangeForPreset(_preset);
    _from = range.from;
    _to = range.to;
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: _from ?? DateTime(now.year, now.month, 1),
        end: _to ?? now,
      ),
    );
    if (picked == null) return;
    setState(() {
      _preset = ReportDatePreset.custom;
      _from = reportDateOnly(picked.start);
      _to = reportDateOnly(picked.end);
    });
  }

  void _selectPreset(ReportDatePreset preset) {
    if (preset == ReportDatePreset.custom) {
      _pickCustomRange();
      return;
    }
    final range = reportDateRangeForPreset(preset);
    setState(() {
      _preset = preset;
      _from = range.from;
      _to = range.to;
    });
  }

  String _chipLabel(ReportDatePreset preset) {
    switch (preset) {
      case ReportDatePreset.today:
        return AppStrings.dateToday;
      case ReportDatePreset.last7Days:
        return AppStrings.dateLast7Days;
      case ReportDatePreset.thisMonth:
        return AppStrings.dateThisMonth;
      case ReportDatePreset.custom:
        if (_preset == ReportDatePreset.custom &&
            _from != null &&
            _to != null) {
          return '${DateFormatter.format(_from!)} – '
              '${DateFormatter.format(_to!)}';
        }
        return AppStrings.dateCustom;
    }
  }

  String? _dateRangeText() {
    if (!widget.showDateFilter || _from == null || _to == null) return null;
    return '${DateFormatter.format(_from!)} – ${DateFormatter.format(_to!)}';
  }

  String _shopName() {
    final settings = ref.read(shopSettingsProvider).asData?.value;
    final name = settings?.name?.trim();
    if (name != null && name.isNotEmpty) return name;
    return AppStrings.appName;
  }

  Rect? _shareOrigin(BuildContext buttonContext) {
    final box = buttonContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _onExport(BuildContext buttonContext) async {
    if (_exporting) return;
    final builder = widget.exportBuilder;
    if (builder == null) return;

    final data = builder(
      ref,
      widget.showDateFilter ? _from : null,
      widget.showDateFilter ? _to : null,
    );
    if (data == null) {
      AppSnackbar.error(context, AppStrings.nothingToExport);
      return;
    }

    setState(() => _exporting = true);
    try {
      await shareReportPdf(
        context: context,
        shopName: _shopName(),
        reportTitle: data.title,
        dateRangeText: _dateRangeText(),
        summaryRows: data.summaryRows,
        headers: data.headers,
        rows: data.rows,
        sharePositionOrigin: _shareOrigin(buttonContext),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final from = widget.showDateFilter ? _from : null;
    final to = widget.showDateFilter ? _to : null;

    return Scaffold(
      appBar: GradientAppBar(
        title: Text(widget.title),
        actions: [
          Builder(
            builder: (buttonContext) => IconButton(
              tooltip: AppStrings.exportShare,
              onPressed: widget.exportBuilder == null || _exporting
                  ? null
                  : () => _onExport(buttonContext),
              icon: _exporting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.ios_share_outlined),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showDateFilter)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: PillChipRow(
                children: [
                  for (final preset in ReportDatePreset.values)
                    PillChip(
                      label: _chipLabel(preset),
                      leading:
                          preset == ReportDatePreset.custom ? '📅' : null,
                      selected: _preset == preset,
                      onTap: () => _selectPreset(preset),
                    ),
                ],
              ),
            ),
          Expanded(
            child: widget.bodyBuilder(context, ref, from, to),
          ),
        ],
      ),
    );
  }
}
