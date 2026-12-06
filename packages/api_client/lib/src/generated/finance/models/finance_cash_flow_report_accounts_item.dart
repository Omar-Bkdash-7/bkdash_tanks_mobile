import 'finance_cash_flow_report_accounts_item_type.dart';

class FinanceCashFlowReportAccountsItem {
  const FinanceCashFlowReportAccountsItem({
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

  factory FinanceCashFlowReportAccountsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceCashFlowReportAccountsItem(
      accountId: json["accountId"] as String,
      code: json["code"] as String,
      name: json["name"] as String,
      type: FinanceCashFlowReportAccountsItemType.fromJson(json["type"]),
      currency: json["currency"] as String,
      openingBalance: json["openingBalance"] as String,
      inflow: json["inflow"] as String,
      outflow: json["outflow"] as String,
      net: json["net"] as String,
      netBase: json["netBase"] as String,
      closingBalance: json["closingBalance"] as String,
    );
  }

  final String accountId;

  final String code;

  final String name;

  final FinanceCashFlowReportAccountsItemType type;

  final String currency;

  final String openingBalance;

  final String inflow;

  final String outflow;

  final String net;

  final String netBase;

  final String closingBalance;

  static const _knownKeys = <String>{
    "accountId",
    "code",
    "name",
    "type",
    "currency",
    "openingBalance",
    "inflow",
    "outflow",
    "net",
    "netBase",
    "closingBalance",
  };

  Map<String, Object?> toJson() => {
    "accountId": this.accountId,
    "code": this.code,
    "name": this.name,
    "type": this.type.toJson(),
    "currency": this.currency,
    "openingBalance": this.openingBalance,
    "inflow": this.inflow,
    "outflow": this.outflow,
    "net": this.net,
    "netBase": this.netBase,
    "closingBalance": this.closingBalance,
  };
}
