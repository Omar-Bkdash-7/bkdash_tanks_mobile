import 'finance_expense_report_rows_item.dart';

class FinanceExpenseReport {
  const FinanceExpenseReport({
    required this.from,
    required this.to,
    required this.baseCurrency,
    required this.rows,
    required this.totalBase,
  });

  factory FinanceExpenseReport.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceExpenseReport(
      from: json["from"] as String,
      to: json["to"] as String,
      baseCurrency: json["baseCurrency"] as String,
      rows: (json["rows"] as List<Object?>)
          .map((item) => FinanceExpenseReportRowsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      totalBase: json["totalBase"] as String,
    );
  }

  final String from;

  final String to;

  final String baseCurrency;

  final List<FinanceExpenseReportRowsItem> rows;

  final String totalBase;

  static const _knownKeys = <String>{"from", "to", "baseCurrency", "rows", "totalBase"};

  Map<String, Object?> toJson() => {
    "from": this.from,
    "to": this.to,
    "baseCurrency": this.baseCurrency,
    "rows": this.rows.map((item) => item.toJson()).toList(),
    "totalBase": this.totalBase,
  };
}
