import 'sales_return_create_response_sales_return_inventory_status.dart';
import 'sales_return_create_response_sales_return_lines_item.dart';
import 'sales_return_create_response_sales_return_status.dart';

class SalesReturnCreateResponseSalesReturn {
  const SalesReturnCreateResponseSalesReturn({
    required this.returnId,
    required this.returnNo,
    required this.invoiceId,
    required this.customerId,
    required this.status,
    required this.inventoryStatus,
    required this.reason,
    required this.returnDate,
    required this.currency,
    required this.fxRate,
    required this.total,
    required this.totalBase,
    required this.version,
    required this.lines,
  });

  factory SalesReturnCreateResponseSalesReturn.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesReturnCreateResponseSalesReturn(
      returnId: json["returnId"] as String,
      returnNo: json["returnNo"] as String,
      invoiceId: json["invoiceId"] as String,
      customerId: json["customerId"] as String,
      status: SalesReturnCreateResponseSalesReturnStatus.fromJson(json["status"]),
      inventoryStatus: SalesReturnCreateResponseSalesReturnInventoryStatus.fromJson(
        json["inventoryStatus"],
      ),
      reason: json["reason"] as String,
      returnDate: json["returnDate"] as String,
      currency: json["currency"] as String,
      fxRate: json["fxRate"] as String,
      total: json["total"] as String,
      totalBase: json["totalBase"] as String,
      version: _readJsonInteger(json["version"]),
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) => SalesReturnCreateResponseSalesReturnLinesItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
    );
  }

  final String returnId;

  final String returnNo;

  final String invoiceId;

  final String customerId;

  final SalesReturnCreateResponseSalesReturnStatus status;

  final SalesReturnCreateResponseSalesReturnInventoryStatus inventoryStatus;

  final String reason;

  final String returnDate;

  final String currency;

  final String fxRate;

  final String total;

  final String totalBase;

  final int version;

  final List<SalesReturnCreateResponseSalesReturnLinesItem> lines;

  static const _knownKeys = <String>{
    "returnId",
    "returnNo",
    "invoiceId",
    "customerId",
    "status",
    "inventoryStatus",
    "reason",
    "returnDate",
    "currency",
    "fxRate",
    "total",
    "totalBase",
    "version",
    "lines",
  };

  Map<String, Object?> toJson() => {
    "returnId": this.returnId,
    "returnNo": this.returnNo,
    "invoiceId": this.invoiceId,
    "customerId": this.customerId,
    "status": this.status.toJson(),
    "inventoryStatus": this.inventoryStatus.toJson(),
    "reason": this.reason,
    "returnDate": this.returnDate,
    "currency": this.currency,
    "fxRate": this.fxRate,
    "total": this.total,
    "totalBase": this.totalBase,
    "version": this.version,
    "lines": this.lines.map((item) => item.toJson()).toList(),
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
