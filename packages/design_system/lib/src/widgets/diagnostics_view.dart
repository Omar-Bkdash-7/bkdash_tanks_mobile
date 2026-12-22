import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_tokens.dart';
import 'buttons.dart';
import 'surfaces.dart';

/// The diagnostics screen's content (design/08, P2.7).
///
/// It renders the facts support needs — app and build, environment, API origin,
/// contract version, connectivity and the recent support codes — and one action
/// that hands the whole report to the share sheet. The values come from
/// [DiagnosticsReport], which is already free of personal data; this widget
/// never reads a session, the network or storage itself.
class BkdDiagnosticsView extends StatelessWidget {
  const BkdDiagnosticsView({super.key, required this.report, required this.onShare});

  final DiagnosticsReport report;

  /// Opens the platform share sheet with [DiagnosticsReport.toShareText].
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String appLine = '${report.appName} ${report.appVersion}+${report.buildNumber}';

    return ListView(
      padding: BkdSpacing.page,
      children: <Widget>[
        Text(l10n.diagnostics_title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _DiagnosticRow(label: l10n.diagnostics_app, value: appLine),
              _DiagnosticRow(label: l10n.diagnostics_environment, value: report.environment),
              _DiagnosticRow(label: l10n.diagnostics_api, value: report.apiOrigin),
              if (report.configVersion != null && report.configVersion!.isNotEmpty)
                _DiagnosticRow(label: l10n.diagnostics_config, value: report.configVersion!),
              if (report.connectivity != null && report.connectivity!.isNotEmpty)
                _DiagnosticRow(label: l10n.diagnostics_connectivity, value: report.connectivity!),
              _DiagnosticRow(
                label: l10n.diagnostics_generated,
                value: report.generatedAt.toUtc().toIso8601String(),
              ),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.diagnostics_supportCodes, style: theme.textTheme.titleMedium),
              const SizedBox(height: BkdSpacing.sm),
              if (report.lastCorrelationIds.isEmpty)
                Text(
                  l10n.diagnostics_noCodes,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                // Selectable: the user may need to read one code over the phone
                // or copy it into a message.
                SelectableText(report.lastCorrelationIds.join('\n')),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.md),
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.diagnostics_timings, style: theme.textTheme.titleMedium),
              const SizedBox(height: BkdSpacing.sm),
              if (report.requestTimings.isEmpty)
                Text(
                  l10n.diagnostics_noTimings,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                SelectableText(report.requestTimings.join('\n')),
            ],
          ),
        ),
        const SizedBox(height: BkdSpacing.lg),
        BkdButton(label: l10n.diagnostics_share, onPressed: onShare),
      ],
    );
  }
}

class _DiagnosticRow extends StatelessWidget {
  const _DiagnosticRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BkdSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: SelectableText(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
