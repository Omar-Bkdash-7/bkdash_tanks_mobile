import 'finance_cash_flow_report_accounts_item.dart';
import 'finance_cash_flow_report_currencies_item.dart';

class FinanceCashFlowReport {
  const FinanceCashFlowReport({
    required this.from,
    required this.to,
    required this.baseCurrency,
    required this.accounts,
    required this.currencies,
    required this.netBase,
  });

  factory FinanceCashFlowReport.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceCashFlowReport(
      from: json["from"] as String,
      to: json["to"] as String,
      baseCurrency: json["baseCurrency"] as String,
      accounts: (json["accounts"] as List<Object?>)
          .map((item) => FinanceCashFlowReportAccountsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      currencies: (json["currencies"] as List<Object?>)
          .map((item) => FinanceCashFlowReportCurrenciesItem.fromJson(item as Map<String, Object?>))
          .toList(),
      netBase: json["netBase"] as String,
    );
  }

  final String from;

  final String to;

  final String baseCurrency;

  final List<FinanceCashFlowReportAccountsItem> accounts;

  final List<FinanceCashFlowReportCurrenciesItem> currencies;

  final String netBase;

  static const _knownKeys = <String>{
    "from",
    "to",
    "baseCurrency",
    "accounts",
    "currencies",
    "netBase",
  };

  Map<String, Object?> toJson() => {
    "from": this.from,
    "to": this.to,
    "baseCurrency": this.baseCurrency,
    "accounts": this.accounts.map((item) => item.toJson()).toList(),
    "currencies": this.currencies.map((item) => item.toJson()).toList(),
    "netBase": this.netBase,
  };
}
