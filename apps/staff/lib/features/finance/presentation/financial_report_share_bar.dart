import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'financial_report_pdf_screen.dart';
import 'financial_report_share_providers.dart';

/// The CSV and PDF share actions under each report.
final class FinancialReportShareBar extends ConsumerWidget {
  const FinancialReportShareBar({
    super.key,
    required this.csv,
    required this.fileName,
    required this.subject,
    required this.printContent,
  });

  final String csv;
  final String fileName;
  final String subject;
  final ReportPrintContent printContent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: BkdButton(
            key: const Key('finance_report_share_csv'),
            label: l10n.finance_reportShareCsv,
            icon: Icons.table_chart_outlined,
            variant: BkdButtonVariant.secondary,
            expand: true,
            onPressed: () => _shareCsv(context, ref, l10n),
          ),
        ),
        const SizedBox(width: BkdSpacing.sm),
        Expanded(
          child: BkdButton(
            key: const Key('finance_report_share_pdf'),
            label: l10n.finance_reportSharePdf,
            icon: Icons.picture_as_pdf_outlined,
            variant: BkdButtonVariant.secondary,
            expand: true,
            onPressed: () => _openPdf(context),
          ),
        ),
      ],
    );
  }

  Future<void> _shareCsv(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    return shareFinancialReport(
      context,
      l10n: l10n,
      share: () => ref.read(financialReportCsvShareProvider)(
        csv: csv,
        fileName: '$fileName.csv',
        subject: subject,
      ),
    );
  }

  Future<void> _openPdf(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FinancialReportPdfScreen(content: printContent, fileName: fileName),
      ),
    );
  }
}
