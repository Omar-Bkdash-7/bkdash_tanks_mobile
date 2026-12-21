import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../../sales/presentation/amount_text.dart';
import '../application/reports_controller.dart';
import '../domain/production_report.dart';
import 'production_report_view.dart';
import 'reports_chart.dart';
import 'reports_csv.dart';

final class OutputReportTab extends ConsumerWidget {
  const OutputReportTab({super.key, required this.period});

  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bool canSeeCosts = ref.watch(permissionsProvider)?.can(Permission.costsRead) ?? false;
    return ProductionReportView<OutputReport>(
      state: ref.watch(outputReportProvider(period)),
      onRetry: () => ref.invalidate(outputReportProvider(period)),
      builder: (report, share) => ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          ProductionReportChartCard(
            title: l10n.reports_output,
            semanticLabel: l10n.reports_chartOutput,
            bars: plannedAgainstActual(
              report.rows.map((row) => (row.itemName, row.goodQty, row.rejectQty)),
            ),
          ),
          BkdCard(
            child: Column(
              children: <Widget>[
                BkdKeyValueRow(label: l10n.reports_good, value: report.totals.goodQty),
                BkdKeyValueRow(label: l10n.reports_reject, value: report.totals.rejectQty),
                const SizedBox(height: BkdSpacing.xs),
                ProductionReportShareButton(
                  onPressed: () => share(outputReportCsv(l10n, report, includeCosts: canSeeCosts)),
                ),
              ],
            ),
          ),
          BkdSectionHeader(title: l10n.reports_rows),
          BkdCard(
            child: Column(
              children: <Widget>[
                for (final row in report.rows)
                  BkdListTile(
                    title: row.itemName,
                    subtitle:
                        '${row.itemSku} · ${l10n.reports_good}: ${row.goodQty} · '
                        '${l10n.reports_reject}: ${row.rejectQty} · '
                        '${l10n.reports_runs}: ${row.runs}',
                    trailing: canSeeCosts ? Text(formatBaseAmount(ref, row.totalCostBase)) : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
