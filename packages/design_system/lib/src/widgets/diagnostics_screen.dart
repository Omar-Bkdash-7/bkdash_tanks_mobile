import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'diagnostics_view.dart';

/// The full-screen diagnostics page (P2.7).
///
/// The app pushes this from its settings or start screen; the content is
/// [BkdDiagnosticsView]. Sharing copies [DiagnosticsReport.toShareText] to the
/// clipboard and confirms it — the report contains no secret, so pasting it
/// into a support message is the intended move and needs no share plugin.
class BkdDiagnosticsScreen extends StatelessWidget {
  const BkdDiagnosticsScreen({super.key, required this.report});

  final DiagnosticsReport report;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.diagnostics_title)),
      body: BkdDiagnosticsView(report: report, onShare: () => _copy(context, l10n)),
    );
  }

  Future<void> _copy(BuildContext context, AppLocalizations l10n) async {
    await Clipboard.setData(ClipboardData(text: report.toShareText()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.diagnostics_copied)));
  }
}
