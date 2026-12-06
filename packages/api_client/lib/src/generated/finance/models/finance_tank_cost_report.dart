import 'finance_tank_cost_report_rows_item.dart';
import 'finance_tank_cost_report_totals.dart';

class FinanceTankCostReport {
  const FinanceTankCostReport({
    required this.from,
    required this.to,
    required this.baseCurrency,
    required this.rows,
    required this.totals,
  });

  factory FinanceTankCostReport.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceTankCostReport(
      from: json["from"] as String,
      to: json["to"] as String,
      baseCurrency: json["baseCurrency"] as String,
      rows: (json["rows"] as List<Object?>)
          .map((item) => FinanceTankCostReportRowsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      totals: FinanceTankCostReportTotals.fromJson(json["totals"] as Map<String, Object?>),
    );
  }

  final String from;

  final String to;

  final String baseCurrency;

  final List<FinanceTankCostReportRowsItem> rows;

  final FinanceTankCostReportTotals totals;

  static const _knownKeys = <String>{"from", "to", "baseCurrency", "rows", "totals"};

  Map<String, Object?> toJson() => {
    "from": this.from,
    "to": this.to,
    "baseCurrency": this.baseCurrency,
    "rows": this.rows.map((item) => item.toJson()).toList(),
    "totals": this.totals.toJson(),
  };
}
