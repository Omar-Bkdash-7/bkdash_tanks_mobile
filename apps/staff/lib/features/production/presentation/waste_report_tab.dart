import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/reports_controller.dart';
import '../domain/production_report.dart';
import 'production_report_view.dart';
import 'reports_chart.dart';
import 'reports_csv.dart';

final class WasteReportTab extends ConsumerWidget {
  const WasteReportTab({super.key, required this.period});

  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ProductionReportView<WasteReport>(
      state: ref.watch(wasteReportProvider(period)),
      onRetry: () => ref.invalidate(wasteReportProvider(period)),
      builder: (report, share) => ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          ProductionReportChartCard(
            title: l10n.reports_waste,
            semanticLabel: l10n.reports_chartWaste,
            bars: plannedAgainstActual(
              report.rows.map((row) => (row.materialName, row.plannedQty ?? '0', row.actualQty)),
            ),
          ),
          BkdCard(
            child: Column(
              children: <Widget>[
                BkdKeyValueRow(label: l10n.reports_planned, value: report.totals.plannedQty),
                BkdKeyValueRow(label: l10n.reports_actual, value: report.totals.actualQty),
                BkdKeyValueRow(
                  label: l10n.reports_wasteQty,
                  value: report.totals.wasteQty,
                  emphasized: true,
                ),
                const SizedBox(height: BkdSpacing.xs),
                ProductionReportShareButton(onPressed: () => share(wasteReportCsv(l10n, report))),
              ],
            ),
          ),
          BkdSectionHeader(title: l10n.reports_rows),
          BkdCard(
            child: Column(
              children: <Widget>[
                for (final row in report.rows)
                  BkdListTile(
                    title: '${row.runNo} · ${row.materialName}',
                    subtitle: <String>[
                      if (row.businessDate case final String date) date,
                      '${l10n.reports_planned}: ${row.plannedQty ?? '—'}',
                      '${l10n.reports_actual}: ${row.actualQty} ${row.unitCode}',
                      if (row.wastePercent case final String percent)
                        '${l10n.reports_wastePercent}: $percent %',
                    ].join(' · '),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
