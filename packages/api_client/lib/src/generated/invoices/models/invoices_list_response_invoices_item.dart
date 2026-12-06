import 'invoices_list_response_invoices_item_delivery_method.dart';
import 'invoices_list_response_invoices_item_delivery_status.dart';
import 'invoices_list_response_invoices_item_lines_item.dart';
import 'invoices_list_response_invoices_item_payment_status.dart';
import 'invoices_list_response_invoices_item_status.dart';

class InvoicesListResponseInvoicesItem {
  const InvoicesListResponseInvoicesItem({
    required this.invoiceId,
    required this.invoiceNo,
    required this.orderId,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.status,
    required this.paymentStatus,
    required this.deliveryStatus,
    required this.stockError,
    required this.currency,
    required this.fxRate,
    required this.invoiceDate,
    required this.dueDate,
    required this.deliveryMethod,
    required this.deliveryAddress,
    required this.deliveryFee,
    required this.deliveredAt,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.total,
    required this.totalBase,
    required this.cogsBase,
    required this.paidAmount,
    required this.note,
    required this.version,
    required this.lines,
  });

  factory InvoicesListResponseInvoicesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("orderId")) {
      throw ArgumentError("Missing required property: orderId");
    }
    if (!json.containsKey("customerPhone")) {
      throw ArgumentError("Missing required property: customerPhone");
    }
    if (!json.containsKey("stockError")) {
      throw ArgumentError("Missing required property: stockError");
    }
    if (!json.containsKey("dueDate")) {
      throw ArgumentError("Missing required property: dueDate");
    }
    if (!json.containsKey("deliveryAddress")) {
      throw ArgumentError("Missing required property: deliveryAddress");
    }
    if (!json.containsKey("deliveredAt")) {
      throw ArgumentError("Missing required property: deliveredAt");
    }
    if (!json.containsKey("cogsBase")) {
      throw ArgumentError("Missing required property: cogsBase");
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
    }
    return InvoicesListResponseInvoicesItem(
      invoiceId: json["invoiceId"] as String,
      invoiceNo: json["invoiceNo"] as String,
      orderId: json["orderId"] as String?,
      customerId: json["customerId"] as String,
      customerName: json["customerName"] as String,
      customerPhone: json["customerPhone"] as String?,
      status: InvoicesListResponseInvoicesItemStatus.fromJson(json["status"]),
      paymentStatus: InvoicesListResponseInvoicesItemPaymentStatus.fromJson(json["paymentStatus"]),
      deliveryStatus: InvoicesListResponseInvoicesItemDeliveryStatus.fromJson(
        json["deliveryStatus"],
      ),
      stockError: json["stockError"] as String?,
      currency: json["currency"] as String,
      fxRate: json["fxRate"] as String,
      invoiceDate: json["invoiceDate"] as String,
      dueDate: json["dueDate"] as String?,
      deliveryMethod: InvoicesListResponseInvoicesItemDeliveryMethod.fromJson(
        json["deliveryMethod"],
      ),
      deliveryAddress: json["deliveryAddress"] as String?,
      deliveryFee: json["deliveryFee"] as String,
      deliveredAt: json["deliveredAt"] as String?,
      subtotal: json["subtotal"] as String,
      discountAmount: json["discountAmount"] as String,
      taxAmount: json["taxAmount"] as String,
      total: json["total"] as String,
      totalBase: json["totalBase"] as String,
      cogsBase: json["cogsBase"] as String?,
      paidAmount: json["paidAmount"] as String,
      note: json["note"] as String?,
      version: _readJsonInteger(json["version"]),
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) =>
                InvoicesListResponseInvoicesItemLinesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
    );
  }

  final String invoiceId;

  final String invoiceNo;

  final String? orderId;

  final String customerId;

  final String customerName;

  final String? customerPhone;

  final InvoicesListResponseInvoicesItemStatus status;

  final InvoicesListResponseInvoicesItemPaymentStatus paymentStatus;

  final InvoicesListResponseInvoicesItemDeliveryStatus deliveryStatus;

  final String? stockError;

  final String currency;

  final String fxRate;

  final String invoiceDate;

  final String? dueDate;

  final InvoicesListResponseInvoicesItemDeliveryMethod deliveryMethod;

  final String? deliveryAddress;

  final String deliveryFee;

  final String? deliveredAt;

  final String subtotal;

  final String discountAmount;

  final String taxAmount;

  final String total;

  final String totalBase;

  final String? cogsBase;

  final String paidAmount;

  final String? note;

  final int version;

  final List<InvoicesListResponseInvoicesItemLinesItem> lines;

  static const _knownKeys = <String>{
    "invoiceId",
    "invoiceNo",
    "orderId",
    "customerId",
    "customerName",
    "customerPhone",
    "status",
    "paymentStatus",
    "deliveryStatus",
    "stockError",
    "currency",
    "fxRate",
    "invoiceDate",
    "dueDate",
    "deliveryMethod",
    "deliveryAddress",
    "deliveryFee",
    "deliveredAt",
    "subtotal",
    "discountAmount",
    "taxAmount",
    "total",
    "totalBase",
    "cogsBase",
    "paidAmount",
    "note",
    "version",
    "lines",
  };

  Map<String, Object?> toJson() => {
    "invoiceId": this.invoiceId,
    "invoiceNo": this.invoiceNo,
    "orderId": this.orderId,
    "customerId": this.customerId,
    "customerName": this.customerName,
    "customerPhone": this.customerPhone,
    "status": this.status.toJson(),
    "paymentStatus": this.paymentStatus.toJson(),
    "deliveryStatus": this.deliveryStatus.toJson(),
    "stockError": this.stockError,
    "currency": this.currency,
    "fxRate": this.fxRate,
    "invoiceDate": this.invoiceDate,
    "dueDate": this.dueDate,
    "deliveryMethod": this.deliveryMethod.toJson(),
    "deliveryAddress": this.deliveryAddress,
    "deliveryFee": this.deliveryFee,
    "deliveredAt": this.deliveredAt,
    "subtotal": this.subtotal,
    "discountAmount": this.discountAmount,
    "taxAmount": this.taxAmount,
    "total": this.total,
    "totalBase": this.totalBase,
    "cogsBase": this.cogsBase,
    "paidAmount": this.paidAmount,
    "note": this.note,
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
