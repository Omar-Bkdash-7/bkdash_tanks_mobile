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

final class FuelReportTab extends ConsumerWidget {
  const FuelReportTab({super.key, required this.period});

  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bool canSeeCosts = ref.watch(permissionsProvider)?.can(Permission.costsRead) ?? false;
    return ProductionReportView<FuelReport>(
      state: ref.watch(fuelReportProvider(period)),
      onRetry: () => ref.invalidate(fuelReportProvider(period)),
      builder: (report, share) => ListView(
        padding: const EdgeInsets.all(BkdSpacing.md),
        children: <Widget>[
          ProductionReportChartCard(
            title: l10n.reports_fuel,
            semanticLabel: l10n.reports_chartFuel,
            bars: <ProductionReportBar>[
              for (final row in report.rows)
                ProductionReportBar(
                  label: row.equipmentName ?? row.equipmentCode ?? row.equipmentId,
                  first: productionReportDecimal(row.quantity),
                  second: null,
                ),
            ],
          ),
          BkdCard(
            child: Column(
              children: <Widget>[
                BkdKeyValueRow(label: l10n.reports_quantity, value: report.totals.quantity),
                if (canSeeCosts)
                  BkdKeyValueRow(
                    label: l10n.reports_cost,
                    value: formatBaseAmount(ref, report.totals.totalCostBase),
                  ),
                const SizedBox(height: BkdSpacing.xs),
                ProductionReportShareButton(
                  onPressed: () => share(fuelReportCsv(l10n, report, includeCosts: canSeeCosts)),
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
                    title: row.equipmentName ?? row.equipmentCode ?? row.equipmentId,
                    subtitle:
                        '${row.fuelSku} · ${row.quantity} ${row.unitCode} · '
                        '${l10n.reports_logs}: ${row.logs}',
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
