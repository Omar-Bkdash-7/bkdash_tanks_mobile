import 'sales_reports_controller_receivables_aging_response_rows_item_bucket.dart';

class SalesReportsControllerReceivablesAgingResponseRowsItem {
  const SalesReportsControllerReceivablesAgingResponseRowsItem({
    required this.invoiceId,
    required this.invoiceNo,
    required this.customerId,
    required this.currency,
    required this.invoiceDate,
    required this.dueDate,
    required this.total,
    required this.paidAmount,
    required this.outstanding,
    required this.daysOverdue,
    required this.bucket,
  });

  factory SalesReportsControllerReceivablesAgingResponseRowsItem.fromJson(
    Map<String, Object?> json,
  ) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("dueDate")) {
      throw ArgumentError("Missing required property: dueDate");
    }
    return SalesReportsControllerReceivablesAgingResponseRowsItem(
      invoiceId: json["invoiceId"] as String,
      invoiceNo: json["invoiceNo"] as String,
      customerId: json["customerId"] as String,
      currency: json["currency"] as String,
      invoiceDate: json["invoiceDate"] as String,
      dueDate: json["dueDate"] as String?,
      total: json["total"] as String,
      paidAmount: json["paidAmount"] as String,
      outstanding: json["outstanding"] as String,
      daysOverdue: _readJsonInteger(json["daysOverdue"]),
      bucket: SalesReportsControllerReceivablesAgingResponseRowsItemBucket.fromJson(json["bucket"]),
    );
  }

  final String invoiceId;

  final String invoiceNo;

  final String customerId;

  final String currency;

  final String invoiceDate;

  final String? dueDate;

  final String total;

  final String paidAmount;

  final String outstanding;

  final int daysOverdue;

  final SalesReportsControllerReceivablesAgingResponseRowsItemBucket bucket;

  static const _knownKeys = <String>{
    "invoiceId",
    "invoiceNo",
    "customerId",
    "currency",
    "invoiceDate",
    "dueDate",
    "total",
    "paidAmount",
    "outstanding",
    "daysOverdue",
    "bucket",
  };

  Map<String, Object?> toJson() => {
    "invoiceId": this.invoiceId,
    "invoiceNo": this.invoiceNo,
    "customerId": this.customerId,
    "currency": this.currency,
    "invoiceDate": this.invoiceDate,
    "dueDate": this.dueDate,
    "total": this.total,
    "paidAmount": this.paidAmount,
    "outstanding": this.outstanding,
    "daysOverdue": this.daysOverdue,
    "bucket": this.bucket.toJson(),
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
