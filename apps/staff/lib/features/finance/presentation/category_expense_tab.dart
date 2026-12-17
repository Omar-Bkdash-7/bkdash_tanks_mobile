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

/// The expenses-by-category report: the backend's category rows and base total.
final class CategoryExpenseTab extends ConsumerWidget {
  const CategoryExpenseTab({super.key, required this.period, required this.selectedCurrency});

  final FinancialReportPeriod period;
  final String? selectedCurrency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return FinancialReportFrame<CategoryExpenseReport>(
      state: ref.watch(categoryExpenseReportProvider(period)),
      onRetry: () => ref.invalidate(categoryExpenseReportProvider(period)),
      builder: (context, ref, result) {
        final CategoryExpenseReport report = result.report;
        final String base = report.baseCurrency;
        String money(String raw) => formatAmountWithCurrency(ref, raw, base);
        final String asOf = reportAsOfText(l10n, result.asOf);
        final String fileName = reportFileName('expenses', report.from, report.to);
        final List<CategoryExpenseRow> chartRows = <CategoryExpenseRow>[...report.rows]
          ..sort((a, b) => reportDecimal(b.amountBase).compareTo(reportDecimal(a.amountBase)));
        final String totalLabel = l10n.finance_expenseReportTotal;
        final FinancialReportLine totalLine = FinancialReportLine(
          label: totalLabel,
          value: money(report.totalBase),
          emphasized: true,
        );

        return FinancialReportPage(
          listKey: const Key('finance_report_expenses_list'),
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
            key: const Key('finance_report_chart_expenses'),
            title: l10n.finance_reportExpenses,
            semanticLabel: l10n.finance_chartExpenses,
            emptyText: l10n.finance_reportNoRows,
            bars: <FinancialReportChartBar>[
              for (final row in chartRows.take(6))
                FinancialReportChartBar(
                  label: row.name,
                  values: <Decimal>[reportDecimal(row.amountBase)],
                ),
            ],
          ),
          totals: FinancialReportLinesCard(
            key: const Key('finance_report_expenses_totals'),
            lines: <FinancialReportLine>[totalLine],
          ),
          shareBar: FinancialReportShareBar(
            csv: categoryExpenseCsv(l10n, report),
            fileName: fileName,
            subject: l10n.finance_reportExpenses,
            printContent: reportPrintContent(
              l10n: l10n,
              title: l10n.finance_reportExpenses,
              from: report.from,
              to: report.to,
              baseCurrency: base,
              asOf: asOf,
              sections: <ReportPrintSection>[
                ReportPrintSection(
                  heading: l10n.finance_chartExpenses,
                  rows: <ReportPrintRow>[
                    for (final row in report.rows)
                      ReportPrintRow(
                        label: '${row.code} · ${row.name}',
                        value: money(row.amountBase),
                      ),
                    reportPrintRows(<FinancialReportLine>[totalLine]).single,
                  ],
                ),
              ],
            ),
          ),
          children: <Widget>[
            BkdSectionHeader(title: l10n.finance_chartExpenses),
            if (report.rows.isEmpty)
              BkdCard(
                key: const Key('finance_report_expenses_empty'),
                child: BkdEmptyState(
                  title: l10n.finance_reportNoRows,
                  icon: Icons.receipt_long_outlined,
                ),
              )
            else
              BkdCard(
                key: const Key('finance_report_expenses_rows'),
                child: Column(
                  children: <Widget>[
                    for (final row in report.rows)
                      BkdListTile(
                        key: Key('finance_report_expense_row_${row.code}'),
                        title: row.name,
                        subtitle: row.code,
                        trailing: Text(money(row.amountBase)),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
