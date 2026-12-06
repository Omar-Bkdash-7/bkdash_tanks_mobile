import 'production_output_report_response_rows_item.dart';
import 'production_output_report_response_totals.dart';

class ProductionOutputReportResponse {
  const ProductionOutputReportResponse({
    required this.from,
    required this.to,
    required this.rows,
    required this.totals,
  });

  factory ProductionOutputReportResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ProductionOutputReportResponse(
      from: json["from"] as String,
      to: json["to"] as String,
      rows: (json["rows"] as List<Object?>)
          .map(
            (item) => ProductionOutputReportResponseRowsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      totals: ProductionOutputReportResponseTotals.fromJson(json["totals"] as Map<String, Object?>),
    );
  }

  final String from;

  final String to;

  final List<ProductionOutputReportResponseRowsItem> rows;

  final ProductionOutputReportResponseTotals totals;

  static const _knownKeys = <String>{"from", "to", "rows", "totals"};

  Map<String, Object?> toJson() => {
    "from": this.from,
    "to": this.to,
    "rows": this.rows.map((item) => item.toJson()).toList(),
    "totals": this.totals.toJson(),
  };
}
