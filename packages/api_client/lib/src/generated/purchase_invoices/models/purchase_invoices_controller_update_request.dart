import 'purchase_invoices_controller_update_request_lines_item.dart';

class PurchaseInvoicesControllerUpdateRequest {
  const PurchaseInvoicesControllerUpdateRequest({
    this.expectedVersion,
    this.supplierInvoiceNo,
    this.invoiceDate,
    this.dueDate,
    this.currency,
    this.fxRate,
    this.taxAmount,
    this.note,
    this.lines,
  });

  factory PurchaseInvoicesControllerUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PurchaseInvoicesControllerUpdateRequest(
      expectedVersion: json.containsKey("expectedVersion")
          ? _readJsonInteger(json["expectedVersion"])
          : null,
      supplierInvoiceNo: json.containsKey("supplierInvoiceNo")
          ? json["supplierInvoiceNo"] as String?
          : null,
      invoiceDate: json.containsKey("invoiceDate") ? json["invoiceDate"] as String : null,
      dueDate: json.containsKey("dueDate") ? json["dueDate"] as String? : null,
      currency: json.containsKey("currency") ? json["currency"] as String : null,
      fxRate: json.containsKey("fxRate") ? json["fxRate"] as String : null,
      taxAmount: json.containsKey("taxAmount") ? json["taxAmount"] as String : null,
      note: json.containsKey("note") ? json["note"] as String? : null,
      lines: json.containsKey("lines")
          ? (json["lines"] as List<Object?>)
                .map(
                  (item) => PurchaseInvoicesControllerUpdateRequestLinesItem.fromJson(
                    item as Map<String, Object?>,
                  ),
                )
                .toList()
          : null,
    );
  }

  final int? expectedVersion;

  final String? supplierInvoiceNo;

  final String? invoiceDate;

  final String? dueDate;

  final String? currency;

  final String? fxRate;

  final String? taxAmount;

  final String? note;

  final List<PurchaseInvoicesControllerUpdateRequestLinesItem>? lines;

  static const _knownKeys = <String>{
    "expectedVersion",
    "supplierInvoiceNo",
    "invoiceDate",
    "dueDate",
    "currency",
    "fxRate",
    "taxAmount",
    "note",
    "lines",
  };

  Map<String, Object?> toJson() => {
    if (this.expectedVersion != null) "expectedVersion": this.expectedVersion,
    if (this.supplierInvoiceNo != null) "supplierInvoiceNo": this.supplierInvoiceNo,
    if (this.invoiceDate != null) "invoiceDate": this.invoiceDate,
    if (this.dueDate != null) "dueDate": this.dueDate,
    if (this.currency != null) "currency": this.currency,
    if (this.fxRate != null) "fxRate": this.fxRate,
    if (this.taxAmount != null) "taxAmount": this.taxAmount,
    if (this.note != null) "note": this.note,
    if (this.lines != null) "lines": this.lines?.map((item) => item.toJson()).toList(),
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
