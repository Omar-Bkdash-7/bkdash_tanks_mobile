import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sales/presentation/amount_text.dart';
import '../application/financial_reports_controller.dart';
import '../domain/financial_report.dart';
import 'financial_report_chart.dart';
import 'financial_report_csv.dart';
import 'financial_report_frame.dart';
import 'financial_report_line.dart';
import 'financial_report_pdf_screen.dart';
import 'financial_report_share_bar.dart';

/// The tank-cost report: each produced item's good units, materials, fuel,
/// wages, total and unit cost, plus the window totals.
final class TankCostTab extends ConsumerWidget {
  const TankCostTab({super.key, required this.period, required this.selectedCurrency});

  final FinancialReportPeriod period;
  final String? selectedCurrency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return FinancialReportFrame<TankCostReport>(
      state: ref.watch(tankCostReportProvider(period)),
      onRetry: () => ref.invalidate(tankCostReportProvider(period)),
      builder: (context, ref, result) {
        final TankCostReport report = result.report;
        final String base = report.baseCurrency;
        String money(String raw) => formatAmountWithCurrency(ref, raw, base);
        final String asOf = reportAsOfText(l10n, result.asOf);
        final String fileName = reportFileName('tank-cost', report.from, report.to);
        final List<TankCostRow> chartRows = <TankCostRow>[...report.rows]
          ..sort((a, b) => reportDecimal(b.totalBase).compareTo(reportDecimal(a.totalBase)));
        final TankCostTotals totals = report.totals;
        final List<FinancialReportLine> totalLines = <FinancialReportLine>[
          FinancialReportLine(label: l10n.finance_tankGoodUnits, value: totals.goodUnits),
          FinancialReportLine(
            label: l10n.finance_tankMaterials,
            value: money(totals.materialsBase),
          ),
          FinancialReportLine(label: l10n.finance_tankFuel, value: money(totals.fuelBase)),
          FinancialReportLine(label: l10n.finance_tankWages, value: money(totals.wagesBase)),
          FinancialReportLine(
            label: l10n.finance_tankTotal,
            value: money(totals.totalBase),
            emphasized: true,
          ),
        ];

        return FinancialReportPage(
          listKey: const Key('finance_report_tankCost_list'),
          notice: selectedCurrency != null && selectedCurrency != base
              ? FinancialReportBaseOnlyNote(currency: base)
              : null,
          meta: FinancialReportMetaCard(
            from: report.from,
            to: report.to,
            currency: base,
            asOfLabel: asOf,
          ),
          chart: FinancialReportChartCard(
            key: const Key('finance_report_chart_tankCost'),
            title: l10n.finance_reportTankCost,
            semanticLabel: l10n.finance_chartTankCost,
            emptyText: l10n.finance_reportNoRows,
            series: <String>[
              l10n.finance_tankMaterials,
              l10n.finance_tankFuel,
              l10n.finance_tankWages,
            ],
            bars: <FinancialReportChartBar>[
              for (final row in chartRows.take(6))
                FinancialReportChartBar(
                  label: row.itemId,
                  values: <Decimal>[
                    reportDecimal(row.materialsBase),
                    reportDecimal(row.fuelBase),
                    reportDecimal(row.wagesBase),
                  ],
                ),
            ],
          ),
          totals: FinancialReportLinesCard(
            key: const Key('finance_report_tankCost_totals'),
            lines: totalLines,
          ),
          shareBar: FinancialReportShareBar(
            csv: tankCostCsv(l10n, report),
            fileName: fileName,
            subject: l10n.finance_reportTankCost,
            printContent: reportPrintContent(
              l10n: l10n,
              title: l10n.finance_reportTankCost,
              from: report.from,
              to: report.to,
              baseCurrency: base,
              asOf: asOf,
              sections: <ReportPrintSection>[
                ReportPrintSection(
                  heading: l10n.finance_reportTankCost,
                  rows: <ReportPrintRow>[
                    for (final row in report.rows)
                      ReportPrintRow(
                        label: '${row.itemId} · ${row.goodUnits} ${l10n.finance_tankGoodUnits}',
                        value: money(row.totalBase),
                      ),
                  ],
                ),
                ReportPrintSection(
                  heading: l10n.finance_tankTotals,
                  rows: reportPrintRows(totalLines),
                ),
              ],
            ),
          ),
          children: <Widget>[
            BkdSectionHeader(title: l10n.finance_tankItem),
            if (report.rows.isEmpty)
              BkdCard(
                key: const Key('finance_report_tankCost_empty'),
                child: BkdEmptyState(
                  title: l10n.finance_reportNoRows,
                  icon: Icons.precision_manufacturing_outlined,
                ),
              )
            else
              for (final row in report.rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                  child: BkdCard(
                    key: Key('finance_report_tank_row_${row.itemId}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(row.itemId, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: BkdSpacing.xs),
                        BkdKeyValueRow(label: l10n.finance_tankGoodUnits, value: row.goodUnits),
                        BkdKeyValueRow(
                          label: l10n.finance_tankMaterials,
                          value: money(row.materialsBase),
                        ),
                        BkdKeyValueRow(label: l10n.finance_tankFuel, value: money(row.fuelBase)),
                        BkdKeyValueRow(label: l10n.finance_tankWages, value: money(row.wagesBase)),
                        BkdKeyValueRow(
                          label: l10n.finance_tankTotal,
                          value: money(row.totalBase),
                          emphasized: true,
                        ),
                        BkdKeyValueRow(
                          label: l10n.finance_tankUnitCost,
                          value: formatReportUnitCost(row.unitCostBase, base),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
