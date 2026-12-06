import 'purchase_invoices_list_response_invoices_item_inventory_status.dart';
import 'purchase_invoices_list_response_invoices_item_lines_item.dart';
import 'purchase_invoices_list_response_invoices_item_payment_status.dart';
import 'purchase_invoices_list_response_invoices_item_status.dart';

class PurchaseInvoicesListResponseInvoicesItem {
  const PurchaseInvoicesListResponseInvoicesItem({
    required this.invoiceId,
    required this.docNo,
    required this.supplierInvoiceNo,
    required this.supplierId,
    required this.status,
    required this.inventoryStatus,
    required this.inventoryError,
    required this.invoiceDate,
    required this.dueDate,
    required this.currency,
    required this.fxRate,
    required this.subtotal,
    required this.taxAmount,
    required this.total,
    required this.totalBase,
    required this.paidAmount,
    required this.paymentStatus,
    required this.note,
    required this.version,
    required this.confirmedAt,
    required this.cancelledAt,
    required this.cancelledBy,
    required this.cancelReason,
    required this.lines,
  });

  factory PurchaseInvoicesListResponseInvoicesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("supplierInvoiceNo")) {
      throw ArgumentError("Missing required property: supplierInvoiceNo");
    }
    if (!json.containsKey("inventoryError")) {
      throw ArgumentError("Missing required property: inventoryError");
    }
    if (!json.containsKey("dueDate")) {
      throw ArgumentError("Missing required property: dueDate");
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
    }
    if (!json.containsKey("confirmedAt")) {
      throw ArgumentError("Missing required property: confirmedAt");
    }
    if (!json.containsKey("cancelledAt")) {
      throw ArgumentError("Missing required property: cancelledAt");
    }
    if (!json.containsKey("cancelledBy")) {
      throw ArgumentError("Missing required property: cancelledBy");
    }
    if (!json.containsKey("cancelReason")) {
      throw ArgumentError("Missing required property: cancelReason");
    }
    return PurchaseInvoicesListResponseInvoicesItem(
      invoiceId: json["invoiceId"] as String,
      docNo: json["docNo"] as String,
      supplierInvoiceNo: json["supplierInvoiceNo"] as String?,
      supplierId: json["supplierId"] as String,
      status: PurchaseInvoicesListResponseInvoicesItemStatus.fromJson(json["status"]),
      inventoryStatus: PurchaseInvoicesListResponseInvoicesItemInventoryStatus.fromJson(
        json["inventoryStatus"],
      ),
      inventoryError: json["inventoryError"] as String?,
      invoiceDate: json["invoiceDate"] as String,
      dueDate: json["dueDate"] as String?,
      currency: json["currency"] as String,
      fxRate: json["fxRate"] as String,
      subtotal: json["subtotal"] as String,
      taxAmount: json["taxAmount"] as String,
      total: json["total"] as String,
      totalBase: json["totalBase"] as String,
      paidAmount: json["paidAmount"] as String,
      paymentStatus: PurchaseInvoicesListResponseInvoicesItemPaymentStatus.fromJson(
        json["paymentStatus"],
      ),
      note: json["note"] as String?,
      version: _readJsonInteger(json["version"]),
      confirmedAt: json["confirmedAt"] as String?,
      cancelledAt: json["cancelledAt"] as String?,
      cancelledBy: json["cancelledBy"] as String?,
      cancelReason: json["cancelReason"] as String?,
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) => PurchaseInvoicesListResponseInvoicesItemLinesItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
    );
  }

  final String invoiceId;

  final String docNo;

  final String? supplierInvoiceNo;

  final String supplierId;

  final PurchaseInvoicesListResponseInvoicesItemStatus status;

  final PurchaseInvoicesListResponseInvoicesItemInventoryStatus inventoryStatus;

  final String? inventoryError;

  final String invoiceDate;

  final String? dueDate;

  final String currency;

  final String fxRate;

  final String subtotal;

  final String taxAmount;

  final String total;

  final String totalBase;

  final String paidAmount;

  final PurchaseInvoicesListResponseInvoicesItemPaymentStatus paymentStatus;

  final String? note;

  final int version;

  final String? confirmedAt;

  final String? cancelledAt;

  final String? cancelledBy;

  final String? cancelReason;

  final List<PurchaseInvoicesListResponseInvoicesItemLinesItem> lines;

  static const _knownKeys = <String>{
    "invoiceId",
    "docNo",
    "supplierInvoiceNo",
    "supplierId",
    "status",
    "inventoryStatus",
    "inventoryError",
    "invoiceDate",
    "dueDate",
    "currency",
    "fxRate",
    "subtotal",
    "taxAmount",
    "total",
    "totalBase",
    "paidAmount",
    "paymentStatus",
    "note",
    "version",
    "confirmedAt",
    "cancelledAt",
    "cancelledBy",
    "cancelReason",
    "lines",
  };

  Map<String, Object?> toJson() => {
    "invoiceId": this.invoiceId,
    "docNo": this.docNo,
    "supplierInvoiceNo": this.supplierInvoiceNo,
    "supplierId": this.supplierId,
    "status": this.status.toJson(),
    "inventoryStatus": this.inventoryStatus.toJson(),
    "inventoryError": this.inventoryError,
    "invoiceDate": this.invoiceDate,
    "dueDate": this.dueDate,
    "currency": this.currency,
    "fxRate": this.fxRate,
    "subtotal": this.subtotal,
    "taxAmount": this.taxAmount,
    "total": this.total,
    "totalBase": this.totalBase,
    "paidAmount": this.paidAmount,
    "paymentStatus": this.paymentStatus.toJson(),
    "note": this.note,
    "version": this.version,
    "confirmedAt": this.confirmedAt,
    "cancelledAt": this.cancelledAt,
    "cancelledBy": this.cancelledBy,
    "cancelReason": this.cancelReason,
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
