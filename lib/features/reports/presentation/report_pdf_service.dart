import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_snackbar.dart';

class ReportPdfSummaryRow {
  const ReportPdfSummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

/// Currency for PDF: uses [CurrencyFormatter] but swaps ₹ for "Rs".
String reportPdfMoney(num amount) =>
    CurrencyFormatter.format(amount).replaceAll('₹', 'Rs ');

String reportPdfSafe(String text) => text.replaceAll('₹', 'Rs ');

pw.Font? _pdfFont;
pw.Font? _pdfFontBold;

Future<void> _ensurePdfFonts() async {
  if (_pdfFont != null && _pdfFontBold != null) return;
  final regular = await rootBundle.load(
    'assets/fonts/PlusJakartaSans-Regular.ttf',
  );
  final bold = await rootBundle.load(
    'assets/fonts/PlusJakartaSans-Bold.ttf',
  );
  _pdfFont = pw.Font.ttf(regular);
  _pdfFontBold = pw.Font.ttf(bold);
}

/// Builds a report PDF and opens the native share sheet.
Future<bool> shareReportPdf({
  required BuildContext context,
  required String shopName,
  required String reportTitle,
  String? dateRangeText,
  List<ReportPdfSummaryRow>? summaryRows,
  required List<String> headers,
  required List<List<String>> rows,
  Rect? sharePositionOrigin,
}) async {
  final hasSummary = summaryRows != null && summaryRows.isNotEmpty;
  if (!hasSummary && rows.isEmpty) {
    if (context.mounted) {
      AppSnackbar.error(context, AppStrings.nothingToExport);
    }
    return false;
  }

  try {
    final file = await buildReportPdfFile(
      shopName: shopName,
      reportTitle: reportTitle,
      dateRangeText: dateRangeText,
      summaryRows: summaryRows,
      headers: headers,
      rows: rows,
    );

    if (!context.mounted) return false;

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: reportTitle,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    return true;
  } catch (_) {
    if (context.mounted) {
      AppSnackbar.error(context, AppStrings.somethingWentWrong);
    }
    return false;
  }
}

Future<File> buildReportPdfFile({
  required String shopName,
  required String reportTitle,
  String? dateRangeText,
  List<ReportPdfSummaryRow>? summaryRows,
  required List<String> headers,
  required List<List<String>> rows,
}) async {
  await _ensurePdfFonts();
  final base = _pdfFont!;
  final bold = _pdfFontBold!;
  final theme = pw.ThemeData.withFont(base: base, bold: bold);

  final generated = DateFormatter.formatWithTime(DateTime.now());
  final doc = pw.Document();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      theme: theme,
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            reportPdfSafe(shopName),
            style: pw.TextStyle(
              font: bold,
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            reportPdfSafe(reportTitle),
            style: pw.TextStyle(
              font: bold,
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          if (dateRangeText != null && dateRangeText.isNotEmpty) ...[
            pw.SizedBox(height: 2),
            pw.Text(
              reportPdfSafe(dateRangeText),
              style: pw.TextStyle(font: base, fontSize: 10),
            ),
          ],
          pw.SizedBox(height: 2),
          pw.Text(
            '${AppStrings.reportGenerated}: ${reportPdfSafe(generated)}',
            style: pw.TextStyle(
              font: base,
              fontSize: 9,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Divider(thickness: 0.5),
          pw.SizedBox(height: 8),
        ],
      ),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          AppStrings.reportPageOf(context.pageNumber, context.pagesCount),
          style: pw.TextStyle(
            font: base,
            fontSize: 9,
            color: PdfColors.grey700,
          ),
        ),
      ),
      build: (context) {
        final widgets = <pw.Widget>[];

        if (summaryRows != null && summaryRows.isNotEmpty) {
          widgets.add(
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final row in summaryRows)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 4),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          reportPdfSafe(row.label),
                          style: pw.TextStyle(font: base, fontSize: 11),
                        ),
                        pw.Text(
                          reportPdfSafe(row.value),
                          style: pw.TextStyle(
                            font: bold,
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                pw.SizedBox(height: 16),
              ],
            ),
          );
        }

        if (headers.isNotEmpty) {
          widgets.add(
            pw.TableHelper.fromTextArray(
              headers: headers.map(reportPdfSafe).toList(),
              data: [
                for (final row in rows)
                  [for (final cell in row) reportPdfSafe(cell)],
              ],
              headerStyle: pw.TextStyle(
                font: bold,
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
              ),
              cellStyle: pw.TextStyle(font: base, fontSize: 9),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey300,
              ),
              cellAlignments: {
                for (var i = 0; i < headers.length; i++)
                  i: i == 0 ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
              },
              border: pw.TableBorder.all(
                color: PdfColors.grey400,
                width: 0.4,
              ),
            ),
          );
        }

        return widgets;
      },
    ),
  );

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/${_reportFileName(reportTitle)}');
  await file.writeAsBytes(await doc.save());
  return file;
}

String _reportFileName(String title) {
  final slug = title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final safe = slug.isEmpty ? 'report' : slug;
  return '${safe}_${DateFormatter.toApi(DateTime.now())}.pdf';
}
