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

/// The profit-and-loss report: totals for revenue, returns, cost of goods,
/// gross profit, expenses, wages and net profit.
final class ProfitLossTab extends ConsumerWidget {
  const ProfitLossTab({super.key, required this.period, required this.selectedCurrency});

  final FinancialReportPeriod period;
  final String? selectedCurrency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return FinancialReportFrame<ProfitLossReport>(
      state: ref.watch(profitLossReportProvider(period)),
      onRetry: () => ref.invalidate(profitLossReportProvider(period)),
      builder: (context, ref, result) {
        final ProfitLossReport report = result.report;
        final String base = report.baseCurrency;
        String money(String raw) => formatAmountWithCurrency(ref, raw, base);
        final String asOf = reportAsOfText(l10n, result.asOf);
        final List<FinancialReportLine> lines = <FinancialReportLine>[
          FinancialReportLine(label: l10n.finance_plRevenue, value: money(report.revenue)),
          FinancialReportLine(label: l10n.finance_plReturns, value: money(report.returns)),
          FinancialReportLine(
            label: l10n.finance_plCostOfGoods,
            value: money(report.costOfGoodsSold),
          ),
          FinancialReportLine(
            label: l10n.finance_plGrossProfit,
            value: money(report.grossProfit),
            emphasized: true,
          ),
          FinancialReportLine(label: l10n.finance_plExpenses, value: money(report.expenses)),
          FinancialReportLine(label: l10n.finance_plWages, value: money(report.wages)),
          FinancialReportLine(
            label: l10n.finance_plNetProfit,
            value: money(report.netProfit),
            emphasized: true,
          ),
        ];
        final String fileName = reportFileName('profit-loss', report.from, report.to);

        return FinancialReportPage(
          listKey: const Key('finance_report_profitLoss_list'),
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
            key: const Key('finance_report_chart_profitLoss'),
            title: l10n.finance_reportProfitLoss,
            semanticLabel: l10n.finance_chartProfitLoss,
            emptyText: l10n.finance_reportNoRows,
            bars: <FinancialReportChartBar>[
              _bar(l10n.finance_plRevenue, report.revenue),
              _bar(l10n.finance_plCostOfGoods, report.costOfGoodsSold),
              _bar(l10n.finance_plExpenses, report.expenses),
              _bar(l10n.finance_plWages, report.wages),
              _bar(l10n.finance_plNetProfit, report.netProfit),
            ],
          ),
          totals: FinancialReportLinesCard(
            key: const Key('finance_report_profitLoss_totals'),
            lines: lines,
          ),
          shareBar: FinancialReportShareBar(
            csv: profitLossCsv(l10n, report),
            fileName: fileName,
            subject: l10n.finance_reportProfitLoss,
            printContent: reportPrintContent(
              l10n: l10n,
              title: l10n.finance_reportProfitLoss,
              from: report.from,
              to: report.to,
              baseCurrency: base,
              asOf: asOf,
              sections: <ReportPrintSection>[
                ReportPrintSection(
                  heading: l10n.finance_reportProfitLoss,
                  rows: reportPrintRows(lines),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  FinancialReportChartBar _bar(String label, String raw) =>
      FinancialReportChartBar(label: label, values: <Decimal>[reportDecimal(raw)]);
}
