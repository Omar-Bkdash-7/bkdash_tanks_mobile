import 'sales_reports_controller_receivables_aging_response_buckets_item.dart';
import 'sales_reports_controller_receivables_aging_response_rows_item.dart';
import 'sales_reports_controller_receivables_aging_response_totals_item.dart';

class SalesReportsControllerReceivablesAgingResponse {
  const SalesReportsControllerReceivablesAgingResponse({
    required this.asOf,
    required this.rows,
    required this.totals,
    required this.buckets,
  });

  factory SalesReportsControllerReceivablesAgingResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesReportsControllerReceivablesAgingResponse(
      asOf: json["asOf"] as String,
      rows: (json["rows"] as List<Object?>)
          .map(
            (item) => SalesReportsControllerReceivablesAgingResponseRowsItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
      totals: (json["totals"] as List<Object?>)
          .map(
            (item) => SalesReportsControllerReceivablesAgingResponseTotalsItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
      buckets: (json["buckets"] as List<Object?>)
          .map(
            (item) => SalesReportsControllerReceivablesAgingResponseBucketsItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
    );
  }

  final String asOf;

  final List<SalesReportsControllerReceivablesAgingResponseRowsItem> rows;

  final List<SalesReportsControllerReceivablesAgingResponseTotalsItem> totals;

  final List<SalesReportsControllerReceivablesAgingResponseBucketsItem> buckets;

  static const _knownKeys = <String>{"asOf", "rows", "totals", "buckets"};

  Map<String, Object?> toJson() => {
    "asOf": this.asOf,
    "rows": this.rows.map((item) => item.toJson()).toList(),
    "totals": this.totals.map((item) => item.toJson()).toList(),
    "buckets": this.buckets.map((item) => item.toJson()).toList(),
  };
}
