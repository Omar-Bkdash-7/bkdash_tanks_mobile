import 'purchase_invoices_controller_create_request_lines_item.dart';

class PurchaseInvoicesControllerCreateRequest {
  const PurchaseInvoicesControllerCreateRequest({
    required this.supplierId,
    this.supplierInvoiceNo,
    required this.invoiceDate,
    this.dueDate,
    required this.currency,
    required this.fxRate,
    this.taxAmount,
    this.note,
    required this.lines,
  });

  factory PurchaseInvoicesControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PurchaseInvoicesControllerCreateRequest(
      supplierId: json["supplierId"] as String,
      supplierInvoiceNo: json.containsKey("supplierInvoiceNo")
          ? json["supplierInvoiceNo"] as String
          : null,
      invoiceDate: json["invoiceDate"] as String,
      dueDate: json.containsKey("dueDate") ? json["dueDate"] as String : null,
      currency: json["currency"] as String,
      fxRate: json["fxRate"] as String,
      taxAmount: json.containsKey("taxAmount") ? json["taxAmount"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) => PurchaseInvoicesControllerCreateRequestLinesItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
    );
  }

  final String supplierId;

  final String? supplierInvoiceNo;

  final String invoiceDate;

  final String? dueDate;

  final String currency;

  final String fxRate;

  final String? taxAmount;

  final String? note;

  final List<PurchaseInvoicesControllerCreateRequestLinesItem> lines;

  static const _knownKeys = <String>{
    "supplierId",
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
    "supplierId": this.supplierId,
    if (this.supplierInvoiceNo != null) "supplierInvoiceNo": this.supplierInvoiceNo,
    "invoiceDate": this.invoiceDate,
    if (this.dueDate != null) "dueDate": this.dueDate,
    "currency": this.currency,
    "fxRate": this.fxRate,
    if (this.taxAmount != null) "taxAmount": this.taxAmount,
    if (this.note != null) "note": this.note,
    "lines": this.lines.map((item) => item.toJson()).toList(),
  };
}
