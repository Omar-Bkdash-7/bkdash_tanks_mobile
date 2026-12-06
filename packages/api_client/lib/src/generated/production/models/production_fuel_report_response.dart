import 'production_fuel_report_response_rows_item.dart';
import 'production_fuel_report_response_totals.dart';

class ProductionFuelReportResponse {
  const ProductionFuelReportResponse({
    required this.from,
    required this.to,
    required this.rows,
    required this.totals,
  });

  factory ProductionFuelReportResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ProductionFuelReportResponse(
      from: json["from"] as String,
      to: json["to"] as String,
      rows: (json["rows"] as List<Object?>)
          .map(
            (item) => ProductionFuelReportResponseRowsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      totals: ProductionFuelReportResponseTotals.fromJson(json["totals"] as Map<String, Object?>),
    );
  }

  final String from;

  final String to;

  final List<ProductionFuelReportResponseRowsItem> rows;

  final ProductionFuelReportResponseTotals totals;

  static const _knownKeys = <String>{"from", "to", "rows", "totals"};

  Map<String, Object?> toJson() => {
    "from": this.from,
    "to": this.to,
    "rows": this.rows.map((item) => item.toJson()).toList(),
    "totals": this.totals.toJson(),
  };
}
