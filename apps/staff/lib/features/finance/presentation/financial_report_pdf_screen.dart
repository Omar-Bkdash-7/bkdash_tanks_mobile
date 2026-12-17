import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/application/receipt_pdf.dart';
import 'financial_report_line.dart';
import 'financial_report_share_providers.dart';

/// The printed representation of a report, rendered by Flutter before the PDF
/// embeds its pixels (the same render-to-image rule as the S3.5 receipt).
final class ReportPrintContent {
  const ReportPrintContent({
    required this.title,
    required this.subtitle,
    required this.asOf,
    required this.sections,
  });

  final String title;
  final String subtitle;
  final String asOf;
  final List<ReportPrintSection> sections;
}

final class ReportPrintSection {
  const ReportPrintSection({required this.heading, required this.rows});

  final String heading;
  final List<ReportPrintRow> rows;
}

final class ReportPrintRow {
  const ReportPrintRow({required this.label, required this.value, this.emphasized = false});

  final String label;
  final String value;
  final bool emphasized;
}

/// Converts formatted report lines into the printed page's rows.
List<ReportPrintRow> reportPrintRows(Iterable<FinancialReportLine> lines) {
  return <ReportPrintRow>[
    for (final line in lines)
      ReportPrintRow(label: line.label, value: line.value, emphasized: line.emphasized),
  ];
}

/// Builds the print content every report shares: title, period/subtitle and
/// the same "as of" stamp shown on screen.
ReportPrintContent reportPrintContent({
  required AppLocalizations l10n,
  required String title,
  required String from,
  required String to,
  required String baseCurrency,
  required String asOf,
  required List<ReportPrintSection> sections,
}) {
  return ReportPrintContent(
    title: title,
    subtitle: '${l10n.finance_reportPeriodRange(from, to)} · $baseCurrency',
    asOf: asOf,
    sections: sections,
  );
}

/// A printable report page with the PDF share.
class FinancialReportPdfScreen extends ConsumerStatefulWidget {
  const FinancialReportPdfScreen({super.key, required this.content, required this.fileName});

  final ReportPrintContent content;

  /// The file name without the `.pdf` suffix.
  final String fileName;

  @override
  ConsumerState<FinancialReportPdfScreen> createState() => _FinancialReportPdfScreenState();
}

class _FinancialReportPdfScreenState extends ConsumerState<FinancialReportPdfScreen> {
  final GlobalKey _boundary = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _sharing = true);
    try {
      await shareFinancialReport(
        context,
        l10n: l10n,
        share: () async {
          // One frame, so a just-opened page has painted before the capture.
          await WidgetsBinding.instance.endOfFrame;
          final Uint8List pdf = await _renderPdf(_boundary);
          final Directory directory = await Directory.systemTemp.createTemp(
            'bkdash_finance_report',
          );
          final File file = File('${directory.path}/${widget.fileName}.pdf');
          await file.writeAsBytes(pdf, flush: true);
          await ref.read(financialReportPdfShareProvider)(
            file: file,
            subject: widget.content.title,
          );
        },
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.finance_reportSharePdf)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(BkdSpacing.md),
              child: BkdButton(
                key: const Key('finance_report_share_pdf_confirm'),
                label: l10n.finance_reportSharePdf,
                icon: Icons.ios_share_outlined,
                loading: _sharing,
                expand: true,
                onPressed: _share,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: const Key('finance_report_pdf_page'),
                padding: const EdgeInsets.all(BkdSpacing.md),
                child: RepaintBoundary(
                  key: _boundary,
                  child: _PrintedFinancialReport(content: widget.content),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Captures the report boundary and turns its pixels into a single-page PDF.
Future<Uint8List> _renderPdf(GlobalKey boundaryKey) async {
  final RenderRepaintBoundary? boundary =
      boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) throw StateError('the report page is not painted');
  final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
  final int width = image.width;
  final int height = image.height;
  final ByteData? bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  if (bytes == null) throw StateError('the report image has no pixels');
  return buildReceiptPdf(rgba: bytes.buffer.asUint8List(), width: width, height: height);
}

/// The printed page: an explicit light theme, so a dark app still prints a
/// white document with black text.
final class _PrintedFinancialReport extends StatelessWidget {
  const _PrintedFinancialReport({required this.content});

  final ReportPrintContent content;

  static const Color _ink = Color(0xFF111111);
  static const Color _muted = Color(0xFF5F6368);
  static const Color _line = Color(0xFFDADCE0);

  @override
  Widget build(BuildContext context) {
    final TextStyle body = const TextStyle(fontSize: 13, color: _ink, height: 1.5);
    final TextStyle small = const TextStyle(fontSize: 11, color: _muted, height: 1.5);

    return Material(
      color: Colors.white,
      child: Container(
        width: 595 / 2,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              content.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink),
            ),
            const SizedBox(height: 4),
            Text(content.subtitle, textAlign: TextAlign.center, style: small),
            Text(content.asOf, textAlign: TextAlign.center, style: small),
            const SizedBox(height: 12),
            Container(height: 1, color: _line),
            for (final section in content.sections) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                section.heading,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _ink),
              ),
              const SizedBox(height: 6),
              for (final row in section.rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 2, child: Text(row.label, style: small)),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: Text(
                          row.value,
                          textAlign: TextAlign.end,
                          style: row.emphasized ? body.copyWith(fontWeight: FontWeight.w700) : body,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 18),
            Text(content.asOf, textAlign: TextAlign.center, style: small),
          ],
        ),
      ),
    );
  }
}
