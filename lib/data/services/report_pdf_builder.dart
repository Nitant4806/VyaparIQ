import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/report_model.dart';

/// Deterministic client/admin-side PDF report builder replacing the
/// non-deployable Python `pdf-generation` stub. Uses the bundled `pdf` package
/// and formats monetary strings cleanly.
class ReportPdfBuilder {
  ReportPdfBuilder._();

  static final PdfColor _navy = PdfColor.fromHex('#14233B');
  static final PdfColor _teal = PdfColor.fromHex('#16A6A1');
  static final PdfColor _muted = PdfColor.fromHex('#475569');
  static final PdfColor _surface = PdfColor.fromHex('#F5F7FA');

  static pw.Font? _cachedBase;
  static pw.Font? _cachedBold;
  static List<pw.Font>? _cachedFallbacks;

  /// Loads bundled Noto Sans fonts (Latin + ₹, Devanagari/Hindi, Gujarati)
  /// once from `assets/fonts/` for full Unicode PDF rendering.
  static Future<void> _ensureBundledFonts() async {
    if (_cachedBase != null) {
      return;
    }
    final baseData = await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
    final hiRegData = await rootBundle.load('assets/fonts/NotoSansDevanagari-Regular.ttf');
    final hiBoldData = await rootBundle.load('assets/fonts/NotoSansDevanagari-Bold.ttf');
    final guRegData = await rootBundle.load('assets/fonts/NotoSansGujarati-Regular.ttf');
    final guBoldData = await rootBundle.load('assets/fonts/NotoSansGujarati-Bold.ttf');

    _cachedBase = pw.Font.ttf(baseData);
    _cachedBold = pw.Font.ttf(boldData);
    _cachedFallbacks = [
      pw.Font.ttf(hiRegData),
      pw.Font.ttf(hiBoldData),
      pw.Font.ttf(guRegData),
      pw.Font.ttf(guBoldData),
    ];
  }

  /// Builds an executive A4 PDF byte buffer for [report] and [content].
  /// Pass [useBundledFonts] = true (default) to render native ₹, Hindi & Gujarati.
  static Future<Uint8List> buildReportPdf({
    required final String businessName,
    required final String businessCategory,
    required final ReportModel report,
    required final ReportContentModel content,
    final pw.Font? baseFont,
    final pw.Font? boldFont,
    final List<pw.Font>? fontFallback,
    final bool useBundledFonts = true,
  }) async {
    pw.Font? resolvedBase = baseFont;
    pw.Font? resolvedBold = boldFont;
    List<pw.Font> resolvedFallbacks = fontFallback ?? const [];

    if (resolvedBase == null && useBundledFonts) {
      try {
        await _ensureBundledFonts();
        resolvedBase = _cachedBase;
        resolvedBold = _cachedBold;
        resolvedFallbacks = _cachedFallbacks ?? const [];
      } on Exception catch (_) {
        // Fallback cleanly to Helvetica in headless environments without asset bundle.
      }
    }

    final doc = pw.Document(
      theme: resolvedBase != null
          ? pw.ThemeData.withFont(
              base: resolvedBase,
              bold: resolvedBold ?? resolvedBase,
              italic: resolvedBase,
              boldItalic: resolvedBold ?? resolvedBase,
              fontFallback: resolvedFallbacks,
            )
          : null,
    );

    final periodLabel =
        '${report.periodStart.toIso8601String().split('T').first} to ${report.periodEnd.toIso8601String().split('T').first}';

    String sanitize(final String text) {
      // Standard Helvetica PDF font cannot render U+20B9 ('₹') or U+2022 ('•') unless a Unicode TTF is loaded.
      if (resolvedBase != null) {
        return text;
      }
      return text
          .replaceAll('₹', 'Rs.')
          .replaceAll('•', '|')
          .replaceAll('—', '-')
          .replaceAll('–', '-');
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (final ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 10),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: _navy, width: 1.2)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'VyaparIQ  |  ${sanitize(businessName)}',
                style: pw.TextStyle(color: _navy, fontWeight: pw.FontWeight.bold, fontSize: 11),
              ),
              pw.Text(
                sanitize(businessCategory.toUpperCase()),
                style: pw.TextStyle(color: _teal, fontWeight: pw.FontWeight.bold, fontSize: 9),
              ),
            ],
          ),
        ),
        footer: (final ctx) => pw.Container(
          alignment: pw.Alignment.centerRight,
          padding: const pw.EdgeInsets.only(top: 8),
          child: pw.Text(
            sanitize('VyaparIQ Analytics  •  Page ${ctx.pageNumber} of ${ctx.pagesCount}'),
            style: pw.TextStyle(color: _muted, fontSize: 8),
          ),
        ),
        build: (final ctx) => [
          pw.SizedBox(height: 12),
          // Title Banner
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: _navy,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  sanitize(report.reportName),
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  sanitize('Period: $periodLabel  •  Type: ${report.reportType.toUpperCase()}'),
                  style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 10),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Executive Summary
          pw.Text(
            'Executive Summary',
            style: pw.TextStyle(color: _navy, fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: _surface,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Text(
              sanitize(content.executiveSummary ?? 'No executive summary provided.'),
              style: const pw.TextStyle(fontSize: 10, lineSpacing: 3),
            ),
          ),
          pw.SizedBox(height: 16),

          // KPI Grid
          if (content.kpis.isNotEmpty) ...[
            pw.Text(
              'Key Performance Indicators',
              style: pw.TextStyle(color: _navy, fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Wrap(
              spacing: 8,
              runSpacing: 8,
              children: content.kpis.map((final kpi) {
                return pw.Container(
                  width: 168,
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(sanitize(kpi.label), style: pw.TextStyle(color: _muted, fontSize: 8.5)),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        sanitize(kpi.value),
                        style: pw.TextStyle(color: _navy, fontSize: 14, fontWeight: pw.FontWeight.bold),
                      ),
                      if (kpi.growthPercent != null)
                        pw.Text(
                          sanitize('${kpi.growthPercent! >= 0 ? '+' : ''}${kpi.growthPercent!.toStringAsFixed(1)}% vs prev'),
                          style: pw.TextStyle(
                            color: kpi.growthPercent! >= 0 ? PdfColors.green700 : PdfColors.red700,
                            fontSize: 8,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
            pw.SizedBox(height: 16),
          ],

          // Insights
          if (content.insights.isNotEmpty) ...[
            pw.Text(
              'Key Insights & Observations',
              style: pw.TextStyle(color: _navy, fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            ...content.insights.map(
              (final ins) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: _surface,
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      sanitize(ins.title),
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(sanitize(ins.description), style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              ),
            ),
            pw.SizedBox(height: 12),
          ],

          // Recommendations
          if (content.recommendations.isNotEmpty) ...[
            pw.Text(
              'Recommended Actions',
              style: pw.TextStyle(color: _navy, fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            ...content.recommendations.map(
              (final rec) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border(left: pw.BorderSide(color: _teal, width: 3)),
                  color: _surface,
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      sanitize('${rec.title} (${rec.priority.toUpperCase()})'),
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(sanitize(rec.description), style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              ),
            ),
            pw.SizedBox(height: 12),
          ],

          // Methodology & Limitations
          pw.Divider(color: PdfColors.grey300),
          pw.SizedBox(height: 6),
          pw.Text(
            sanitize('Methodology: ${content.methodology}'),
            style: pw.TextStyle(color: _muted, fontSize: 8.5),
          ),
          if (content.dataLimitations != null && content.dataLimitations!.isNotEmpty) ...[
            pw.SizedBox(height: 3),
            pw.Text(
              sanitize('Data Limitations: ${content.dataLimitations!}'),
              style: pw.TextStyle(color: _muted, fontSize: 8.5),
            ),
          ],
          pw.SizedBox(height: 3),
          pw.Text(
            'Note: Recommendations are data-informed hypotheses for testing, not financial or legal advice.',
            style: pw.TextStyle(color: _muted, fontSize: 8, fontStyle: pw.FontStyle.italic),
          ),
        ],
      ),
    );

    return doc.save();
  }
}
