/// The four financial reports of S8.5: profit and loss, cash flow, expenses by
/// category and tank cost.
///
/// Every amount stays the decimal string the server sent, so a screen shows
/// the backend's totals without doing its own arithmetic.
library;

/// `GET /v1/reports/profit-loss`.
final class ProfitLossReport {
  const ProfitLossReport({
    required this.from,
    required this.to,
    required this.baseCurrency,
    required this.revenue,
    required this.returns,
    required this.costOfGoodsSold,
    required this.grossProfit,
    required this.expenses,
    required this.wages,
    required this.netProfit,
  });

  factory ProfitLossReport.fromJson(Map<String, Object?> json) {
    return ProfitLossReport(
      from: _string(json, 'from'),
      to: _string(json, 'to'),
      baseCurrency: _currency(json, 'baseCurrency'),
      revenue: _amount(json, 'revenue'),
      returns: _amount(json, 'returns'),
      costOfGoodsSold: _amount(json, 'costOfGoodsSold'),
      grossProfit: _amount(json, 'grossProfit'),
      expenses: _amount(json, 'expenses'),
      wages: _amount(json, 'wages'),
      netProfit: _amount(json, 'netProfit'),
    );
  }

  final String from;
  final String to;
  final String baseCurrency;
  final String revenue;
  final String returns;
  final String costOfGoodsSold;
  final String grossProfit;
  final String expenses;
  final String wages;
  final String netProfit;
}

/// Whether a cash-flow account is a cashbox or a bank account.
enum CashFlowAccountType {
  cash('CASH'),
  bank('BANK');

  const CashFlowAccountType(this.wireName);

  final String wireName;

  static CashFlowAccountType parse(Object? value) {
    for (final type in CashFlowAccountType.values) {
      if (type.wireName == value) return type;
    }
    throw FormatException('unknown cash flow account type: $value');
  }
}

/// One account's part of the cash-flow report.
final class CashFlowAccount {
  const CashFlowAccount({
    required this.accountId,
    required this.code,
    required this.name,
    required this.type,
    required this.currency,
    required this.openingBalance,
    required this.inflow,
    required this.outflow,
    required this.net,
    required this.netBase,
    required this.closingBalance,
  });

  factory CashFlowAccount.fromJson(Map<String, Object?> json) {
    return CashFlowAccount(
      accountId: _string(json, 'accountId'),
      code: _string(json, 'code'),
      name: _string(json, 'name'),
      type: CashFlowAccountType.parse(json['type']),
      currency: _currency(json, 'currency'),
      openingBalance: _amount(json, 'openingBalance'),
      inflow: _amount(json, 'inflow'),
      outflow: _amount(json, 'outflow'),
      net: _amount(json, 'net'),
      netBase: _amount(json, 'netBase'),
      closingBalance: _amount(json, 'closingBalance'),
    );
  }

  final String accountId;
  final String code;
  final String name;
  final CashFlowAccountType type;
  final String currency;
  final String openingBalance;
  final String inflow;
  final String outflow;
  final String net;
  final String netBase;
  final String closingBalance;
}

/// One currency's totals in the cash-flow report.
final class CashFlowCurrency {
  const CashFlowCurrency({
    required this.currency,
    required this.inflow,
    required this.outflow,
    required this.net,
  });

  factory CashFlowCurrency.fromJson(Map<String, Object?> json) {
    return CashFlowCurrency(
      currency: _currency(json, 'currency'),
      inflow: _amount(json, 'inflow'),
      outflow: _amount(json, 'outflow'),
      net: _amount(json, 'net'),
    );
  }

  final String currency;
  final String inflow;
  final String outflow;
  final String net;
}

/// `GET /v1/reports/cash-flow`.
final class CashFlowReport {
  const CashFlowReport({
    required this.from,
    required this.to,
    required this.baseCurrency,
    required this.accounts,
    required this.currencies,
    required this.netBase,
  });

  factory CashFlowReport.fromJson(Map<String, Object?> json) {
    return CashFlowReport(
      from: _string(json, 'from'),
      to: _string(json, 'to'),
      baseCurrency: _currency(json, 'baseCurrency'),
      accounts: _list(json, 'accounts', CashFlowAccount.fromJson),
      currencies: _list(json, 'currencies', CashFlowCurrency.fromJson),
      netBase: _amount(json, 'netBase'),
    );
  }

  final String from;
  final String to;
  final String baseCurrency;
  final List<CashFlowAccount> accounts;
  final List<CashFlowCurrency> currencies;
  final String netBase;
}

/// One category's expenses in the report.
///
/// `categoryId` is nullable in the contract but always present as a key, so a
/// missing key is a contract break rather than a quiet null.
final class CategoryExpenseRow {
  const CategoryExpenseRow({
    required this.code,
    required this.name,
    required this.categoryId,
    required this.amountBase,
  });

  factory CategoryExpenseRow.fromJson(Map<String, Object?> json) {
    return CategoryExpenseRow(
      code: _string(json, 'code'),
      name: _string(json, 'name'),
      categoryId: _nullableString(json, 'categoryId'),
      amountBase: _amount(json, 'amountBase'),
    );
  }

  final String code;
  final String name;
  final String? categoryId;
  final String amountBase;
}

/// `GET /v1/reports/expenses`.
final class CategoryExpenseReport {
  const CategoryExpenseReport({
    required this.from,
    required this.to,
    required this.baseCurrency,
    required this.rows,
    required this.totalBase,
  });

  factory CategoryExpenseReport.fromJson(Map<String, Object?> json) {
    return CategoryExpenseReport(
      from: _string(json, 'from'),
      to: _string(json, 'to'),
      baseCurrency: _currency(json, 'baseCurrency'),
      rows: _list(json, 'rows', CategoryExpenseRow.fromJson),
      totalBase: _amount(json, 'totalBase'),
    );
  }

  final String from;
  final String to;
  final String baseCurrency;
  final List<CategoryExpenseRow> rows;
  final String totalBase;
}

/// One produced item's cost in the tank-cost report.
final class TankCostRow {
  const TankCostRow({
    required this.itemId,
    required this.goodUnits,
    required this.materialsBase,
    required this.fuelBase,
    required this.wagesBase,
    required this.totalBase,
    required this.unitCostBase,
  });

  factory TankCostRow.fromJson(Map<String, Object?> json) {
    return TankCostRow(
      itemId: _string(json, 'itemId'),
      goodUnits: _quantity(json, 'goodUnits'),
      materialsBase: _amount(json, 'materialsBase'),
      fuelBase: _amount(json, 'fuelBase'),
      wagesBase: _amount(json, 'wagesBase'),
      totalBase: _amount(json, 'totalBase'),
      unitCostBase: _unitCost(json, 'unitCostBase'),
    );
  }

  final String itemId;
  final String goodUnits;
  final String materialsBase;
  final String fuelBase;
  final String wagesBase;
  final String totalBase;
  final String unitCostBase;
}

/// The summed cost of the window in the tank-cost report.
final class TankCostTotals {
  const TankCostTotals({
    required this.goodUnits,
    required this.materialsBase,
    required this.fuelBase,
    required this.wagesBase,
    required this.totalBase,
  });

  factory TankCostTotals.fromJson(Map<String, Object?> json) {
    return TankCostTotals(
      goodUnits: _quantity(json, 'goodUnits'),
      materialsBase: _amount(json, 'materialsBase'),
      fuelBase: _amount(json, 'fuelBase'),
      wagesBase: _amount(json, 'wagesBase'),
      totalBase: _amount(json, 'totalBase'),
    );
  }

  final String goodUnits;
  final String materialsBase;
  final String fuelBase;
  final String wagesBase;
  final String totalBase;
}

/// `GET /v1/reports/tank-cost`.
final class TankCostReport {
  const TankCostReport({
    required this.from,
    required this.to,
    required this.baseCurrency,
    required this.rows,
    required this.totals,
  });

  factory TankCostReport.fromJson(Map<String, Object?> json) {
    return TankCostReport(
      from: _string(json, 'from'),
      to: _string(json, 'to'),
      baseCurrency: _currency(json, 'baseCurrency'),
      rows: _list(json, 'rows', TankCostRow.fromJson),
      totals: TankCostTotals.fromJson(_map(json, 'totals')),
    );
  }

  final String from;
  final String to;
  final String baseCurrency;
  final List<TankCostRow> rows;
  final TankCostTotals totals;
}

List<T> _list<T>(Map<String, Object?> json, String key, T Function(Map<String, Object?>) parse) {
  final Object? rows = json[key];
  if (rows is! List<Object?>) throw FormatException('report.$key must be a list');
  return <T>[
    for (final row in rows)
      if (row is Map<String, Object?>)
        parse(row)
      else
        throw FormatException('report.$key rows must be objects'),
  ];
}

Map<String, Object?> _map(Map<String, Object?> json, String key) {
  final Object? value = json[key];
  if (value is Map<String, Object?>) return value;
  throw FormatException('report.$key must be an object');
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('report.$key must be a non-empty string, got $value');
}

String? _nullableString(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) {
    throw FormatException('report.$key must be present, even when null');
  }
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('report.$key must be a string or null, got $value');
}

final RegExp _currencyPattern = RegExp(r'^[A-Z]{3}$');
final RegExp _amountPattern = RegExp(r'^-?\d{1,16}(\.\d{1,2})?$');
final RegExp _quantityPattern = RegExp(r'^-?\d{1,16}(\.\d{1,3})?$');
final RegExp _unitCostPattern = RegExp(r'^-?\d{1,16}(\.\d{1,6})?$');

String _currency(Map<String, Object?> map, String key) {
  final String value = _string(map, key);
  if (!_currencyPattern.hasMatch(value)) {
    throw FormatException('report.$key must be a three-letter currency code, got $value');
  }
  return value;
}

String _amount(Map<String, Object?> map, String key) =>
    _matching(map, key, _amountPattern, 'an amount with at most two decimals');

String _quantity(Map<String, Object?> map, String key) =>
    _matching(map, key, _quantityPattern, 'a quantity with at most three decimals');

String _unitCost(Map<String, Object?> map, String key) =>
    _matching(map, key, _unitCostPattern, 'a unit cost with at most six decimals');

String _matching(Map<String, Object?> map, String key, RegExp pattern, String shape) {
  final String value = _string(map, key);
  if (!pattern.hasMatch(value)) {
    throw FormatException('report.$key must be $shape, got $value');
  }
  return value;
}
