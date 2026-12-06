import 'sales_reports_controller_receivables_aging_response_buckets_item_bucket.dart';

class SalesReportsControllerReceivablesAgingResponseBucketsItem {
  const SalesReportsControllerReceivablesAgingResponseBucketsItem({
    required this.bucket,
    required this.outstanding,
  });

  factory SalesReportsControllerReceivablesAgingResponseBucketsItem.fromJson(
    Map<String, Object?> json,
  ) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesReportsControllerReceivablesAgingResponseBucketsItem(
      bucket: SalesReportsControllerReceivablesAgingResponseBucketsItemBucket.fromJson(
        json["bucket"],
      ),
      outstanding: json["outstanding"] as String,
    );
  }

  final SalesReportsControllerReceivablesAgingResponseBucketsItemBucket bucket;

  final String outstanding;

  static const _knownKeys = <String>{"bucket", "outstanding"};

  Map<String, Object?> toJson() => {
    "bucket": this.bucket.toJson(),
    "outstanding": this.outstanding,
  };
}
