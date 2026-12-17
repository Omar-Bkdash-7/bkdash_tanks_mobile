import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../application/financial_reports_controller.dart';
import 'cash_flow_tab.dart';
import 'category_expense_tab.dart';
import 'financial_report_filters.dart';
import 'profit_loss_tab.dart';
import 'tank_cost_tab.dart';

/// The financial reports screen of S8.5 (design/07, `reports:read`).
///
/// Four tabs share one date window and one display currency: profit and loss,
/// cash flow, expenses by category and tank cost. Each report keeps the
/// backend's amounts as decimal strings and shows a chart with a semantics
/// label, totals as the backend sent them, rows as a table, the "as of" receive
/// stamp, and CSV and rendered-to-image PDF shares.
///
/// The gateway's report routes accept only `from` and `to` and answer in the
/// base currency. The currency selector is a display filter: it narrows the
/// cash-flow accounts, currency totals and chart to one currency, and leaves
/// the other reports in the base currency with a note. Changing it never
/// refetches a report.
class FinancialReportsScreen extends ConsumerWidget {
  const FinancialReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    final bool canRead = permissions?.can(Permission.reportsRead) ?? false;
    final FinancialReportPeriod period = ref.watch(financialReportPeriodProvider);
    final String? chosenCurrency = ref.watch(financialReportCurrencyProvider);
    final List<String> currencies = salesCurrencies(ref);
    final String? selectedCurrency = chosenCurrency != null && currencies.contains(chosenCurrency)
        ? chosenCurrency
        : null;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.finance_reportsTitle),
          bottom: canRead
              ? TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: <Widget>[
                    Tab(
                      key: const Key('finance_report_tab_profitLoss'),
                      text: l10n.finance_reportProfitLoss,
                    ),
                    Tab(
                      key: const Key('finance_report_tab_cashFlow'),
                      text: l10n.finance_reportCashFlow,
                    ),
                    Tab(
                      key: const Key('finance_report_tab_expenses'),
                      text: l10n.finance_reportExpenses,
                    ),
                    Tab(
                      key: const Key('finance_report_tab_tankCost'),
                      text: l10n.finance_reportTankCost,
                    ),
                  ],
                )
              : null,
        ),
        body: SafeArea(
          child: !canRead
              ? const BkdForbiddenState()
              : Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      children: <Widget>[
                        FinancialReportFilters(
                          period: period,
                          selectedCurrency: selectedCurrency,
                          currencies: currencies,
                        ),
                        Expanded(
                          child: TabBarView(
                            children: <Widget>[
                              ProfitLossTab(period: period, selectedCurrency: selectedCurrency),
                              CashFlowTab(period: period, selectedCurrency: selectedCurrency),
                              CategoryExpenseTab(
                                period: period,
                                selectedCurrency: selectedCurrency,
                              ),
                              TankCostTab(period: period, selectedCurrency: selectedCurrency),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
