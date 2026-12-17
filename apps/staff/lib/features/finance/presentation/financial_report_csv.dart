import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/financial_report.dart';

/// CSV is quoted per the RFC's simplest rule: a field with a separator, a
/// quote or a newline is wrapped, and its quotes are doubled.
String _csvField(String value) {
  if (!value.contains(RegExp('[,"\n]'))) return value;
  return '"${value.replaceAll('"', '""')}"';
}

String _csvLine(List<Object?> values) =>
    values.map((value) => _csvField('${value ?? ''}')).join(',');

String _csvDocument(Iterable<List<Object?>> rows) => rows.map(_csvLine).join('\n');

String profitLossCsv(AppLocalizations l10n, ProfitLossReport report) {
  return _csvDocument(<List<Object?>>[
    <Object?>[l10n.finance_reportCsvMetric, l10n.finance_reportCsvAmount],
    <Object?>[l10n.finance_plRevenue, report.revenue],
    <Object?>[l10n.finance_plReturns, report.returns],
    <Object?>[l10n.finance_plCostOfGoods, report.costOfGoodsSold],
    <Object?>[l10n.finance_plGrossProfit, report.grossProfit],
    <Object?>[l10n.finance_plExpenses, report.expenses],
    <Object?>[l10n.finance_plWages, report.wages],
    <Object?>[l10n.finance_plNetProfit, report.netProfit],
  ]);
}

String cashFlowCsv(AppLocalizations l10n, CashFlowReport report) {
  return _csvDocument(<List<Object?>>[
    <Object?>[
      l10n.finance_code,
      l10n.finance_name,
      l10n.finance_reportCurrency,
      l10n.finance_cashOpening,
      l10n.finance_cashInflow,
      l10n.finance_cashOutflow,
      l10n.finance_cashNet,
      l10n.finance_cashNetBase,
      l10n.finance_cashClosing,
    ],
    for (final account in report.accounts)
      <Object?>[
        account.code,
        account.name,
        account.currency,
        account.openingBalance,
        account.inflow,
        account.outflow,
        account.net,
        account.netBase,
        account.closingBalance,
      ],
    <Object?>[],
    <Object?>[
      l10n.finance_reportCurrency,
      l10n.finance_cashInflow,
      l10n.finance_cashOutflow,
      l10n.finance_cashNet,
    ],
    for (final currency in report.currencies)
      <Object?>[currency.currency, currency.inflow, currency.outflow, currency.net],
    <Object?>[],
    <Object?>[l10n.finance_cashNetBaseTotal, report.netBase],
  ]);
}

String categoryExpenseCsv(AppLocalizations l10n, CategoryExpenseReport report) {
  return _csvDocument(<List<Object?>>[
    <Object?>[l10n.finance_code, l10n.finance_expenseCategory, l10n.finance_expenseAmountBase],
    for (final row in report.rows) <Object?>[row.code, row.name, row.amountBase],
    <Object?>[l10n.finance_expenseReportTotal, '', report.totalBase],
  ]);
}

String tankCostCsv(AppLocalizations l10n, TankCostReport report) {
  return _csvDocument(<List<Object?>>[
    <Object?>[
      l10n.finance_tankItem,
      l10n.finance_tankGoodUnits,
      l10n.finance_tankMaterials,
      l10n.finance_tankFuel,
      l10n.finance_tankWages,
      l10n.finance_tankTotal,
      l10n.finance_tankUnitCost,
    ],
    for (final row in report.rows)
      <Object?>[
        row.itemId,
        row.goodUnits,
        row.materialsBase,
        row.fuelBase,
        row.wagesBase,
        row.totalBase,
        row.unitCostBase,
      ],
    <Object?>[
      l10n.finance_tankTotals,
      report.totals.goodUnits,
      report.totals.materialsBase,
      report.totals.fuelBase,
      report.totals.wagesBase,
      report.totals.totalBase,
      '',
    ],
  ]);
}
