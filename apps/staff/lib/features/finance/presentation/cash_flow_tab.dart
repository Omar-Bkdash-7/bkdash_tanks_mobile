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

/// The cash-flow report: each account's opening balance, flows, net, base net
/// and closing balance, plus per-currency totals and the full base net total.
///
/// The currency selector only narrows the displayed accounts, currency totals
/// and chart to that currency; the backend's base-currency total stays as sent.
final class CashFlowTab extends ConsumerWidget {
  const CashFlowTab({super.key, required this.period, required this.selectedCurrency});

  final FinancialReportPeriod period;
  final String? selectedCurrency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return FinancialReportFrame<CashFlowReport>(
      state: ref.watch(cashFlowReportProvider(period)),
      onRetry: () => ref.invalidate(cashFlowReportProvider(period)),
      builder: (context, ref, result) {
        final CashFlowReport report = result.report;
        final String base = report.baseCurrency;
        String money(String raw, String currency) => formatAmountWithCurrency(ref, raw, currency);
        final String asOf = reportAsOfText(l10n, result.asOf);
        final String fileName = reportFileName('cash-flow', report.from, report.to);

        final List<CashFlowAccount> accounts = selectedCurrency == null
            ? report.accounts
            : report.accounts.where((account) => account.currency == selectedCurrency).toList();
        final List<CashFlowCurrency> currencies = selectedCurrency == null
            ? report.currencies
            : report.currencies.where((currency) => currency.currency == selectedCurrency).toList();

        final List<ReportPrintRow> currencyRows = <ReportPrintRow>[
          for (final currency in currencies)
            ReportPrintRow(
              label: currency.currency,
              value:
                  '${l10n.finance_cashInflow}: ${money(currency.inflow, currency.currency)} · '
                  '${l10n.finance_cashOutflow}: ${money(currency.outflow, currency.currency)} · '
                  '${l10n.finance_cashNet}: ${money(currency.net, currency.currency)}',
            ),
          ReportPrintRow(
            label: l10n.finance_cashNetBaseTotal,
            value: money(report.netBase, base),
            emphasized: true,
          ),
        ];
        final List<ReportPrintSection> printSections = <ReportPrintSection>[
          for (final account in accounts) _accountSection(l10n, account, money, base),
          ReportPrintSection(heading: l10n.finance_cashByCurrency, rows: currencyRows),
        ];

        return FinancialReportPage(
          listKey: const Key('finance_report_cashFlow_list'),
          meta: FinancialReportMetaCard(
            from: report.from,
            to: report.to,
            currency: base,
            asOfLabel: asOf,
          ),
          chart: FinancialReportChartCard(
            key: const Key('finance_report_chart_cashFlow'),
            title: l10n.finance_reportCashFlow,
            semanticLabel: l10n.finance_chartCashFlow,
            emptyText: l10n.finance_reportNoRows,
            bars: <FinancialReportChartBar>[
              for (final account in accounts)
                FinancialReportChartBar(
                  label: account.code,
                  values: <Decimal>[reportDecimal(account.netBase)],
                ),
            ],
          ),
          totals: FinancialReportLinesCard(
            key: const Key('finance_report_cashFlow_totals'),
            lines: <FinancialReportLine>[
              FinancialReportLine(
                label: l10n.finance_cashNetBaseTotal,
                value: money(report.netBase, base),
                emphasized: true,
              ),
            ],
          ),
          shareBar: FinancialReportShareBar(
            csv: cashFlowCsv(l10n, report),
            fileName: fileName,
            subject: l10n.finance_reportCashFlow,
            printContent: reportPrintContent(
              l10n: l10n,
              title: l10n.finance_reportCashFlow,
              from: report.from,
              to: report.to,
              baseCurrency: base,
              asOf: asOf,
              sections: printSections,
            ),
          ),
          children: <Widget>[
            if (currencies.isNotEmpty) ...<Widget>[
              BkdSectionHeader(title: l10n.finance_cashByCurrency),
              BkdCard(
                key: const Key('finance_report_cashFlow_currencies'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (final currency in currencies) ...<Widget>[
                      Text(currency.currency, style: Theme.of(context).textTheme.titleSmall),
                      BkdKeyValueRow(
                        label: l10n.finance_cashInflow,
                        value: money(currency.inflow, currency.currency),
                      ),
                      BkdKeyValueRow(
                        label: l10n.finance_cashOutflow,
                        value: money(currency.outflow, currency.currency),
                      ),
                      BkdKeyValueRow(
                        label: l10n.finance_cashNet,
                        value: money(currency.net, currency.currency),
                      ),
                      const SizedBox(height: BkdSpacing.xs),
                    ],
                  ],
                ),
              ),
            ],
            BkdSectionHeader(title: l10n.finance_cashAccounts),
            if (accounts.isEmpty)
              BkdCard(
                key: const Key('finance_report_cashFlow_empty'),
                child: BkdEmptyState(
                  title: l10n.finance_reportNoRows,
                  icon: Icons.account_balance_wallet_outlined,
                ),
              )
            else
              for (final account in accounts)
                Padding(
                  padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                  child: BkdCard(
                    key: Key('finance_report_cashFlow_account_${account.accountId}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${account.code} · ${account.name}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: BkdSpacing.xxs),
                        Text(
                          '${_cashFlowTypeLabel(l10n, account.type)} · ${account.currency}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: BkdSpacing.xs),
                        for (final line in _accountLines(l10n, account, money, base))
                          BkdKeyValueRow(label: line.label, value: line.value),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }

  ReportPrintSection _accountSection(
    AppLocalizations l10n,
    CashFlowAccount account,
    String Function(String raw, String currency) money,
    String base,
  ) {
    return ReportPrintSection(
      heading: '${account.code} · ${account.name}',
      rows: reportPrintRows(_accountLines(l10n, account, money, base)),
    );
  }

  List<FinancialReportLine> _accountLines(
    AppLocalizations l10n,
    CashFlowAccount account,
    String Function(String raw, String currency) money,
    String base,
  ) {
    return <FinancialReportLine>[
      FinancialReportLine(
        label: l10n.finance_cashOpening,
        value: money(account.openingBalance, account.currency),
      ),
      FinancialReportLine(
        label: l10n.finance_cashInflow,
        value: money(account.inflow, account.currency),
      ),
      FinancialReportLine(
        label: l10n.finance_cashOutflow,
        value: money(account.outflow, account.currency),
      ),
      FinancialReportLine(label: l10n.finance_cashNet, value: money(account.net, account.currency)),
      FinancialReportLine(label: l10n.finance_cashNetBase, value: money(account.netBase, base)),
      FinancialReportLine(
        label: l10n.finance_cashClosing,
        value: money(account.closingBalance, account.currency),
      ),
    ];
  }

  String _cashFlowTypeLabel(AppLocalizations l10n, CashFlowAccountType type) => switch (type) {
    CashFlowAccountType.cash => l10n.finance_typeCash,
    CashFlowAccountType.bank => l10n.finance_typeBank,
  };
}
