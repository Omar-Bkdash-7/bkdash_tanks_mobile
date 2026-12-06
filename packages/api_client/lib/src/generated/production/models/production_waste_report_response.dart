import 'production_waste_report_response_rows_item.dart';
import 'production_waste_report_response_totals.dart';

class ProductionWasteReportResponse {
  const ProductionWasteReportResponse({
    required this.from,
    required this.to,
    required this.rows,
    required this.totals,
  });

  factory ProductionWasteReportResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ProductionWasteReportResponse(
      from: json["from"] as String,
      to: json["to"] as String,
      rows: (json["rows"] as List<Object?>)
          .map(
            (item) => ProductionWasteReportResponseRowsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      totals: ProductionWasteReportResponseTotals.fromJson(json["totals"] as Map<String, Object?>),
    );
  }

  final String from;

  final String to;

  final List<ProductionWasteReportResponseRowsItem> rows;

  final ProductionWasteReportResponseTotals totals;

  static const _knownKeys = <String>{"from", "to", "rows", "totals"};

  Map<String, Object?> toJson() => {
    "from": this.from,
    "to": this.to,
    "rows": this.rows.map((item) => item.toJson()).toList(),
    "totals": this.totals.toJson(),
  };
}
