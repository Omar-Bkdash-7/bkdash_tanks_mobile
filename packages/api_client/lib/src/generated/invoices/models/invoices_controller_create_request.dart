import 'invoices_controller_create_request_delivery_method.dart';
import 'invoices_controller_create_request_lines_item.dart';

class InvoicesControllerCreateRequest {
  const InvoicesControllerCreateRequest({
    this.permissions,
    this.orderId,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.currency,
    this.fxRate,
    this.invoiceDate,
    this.dueDate,
    this.deliveryMethod,
    this.deliveryAddress,
    this.deliveryFee,
    this.discountAmount,
    this.taxAmount,
    this.note,
    this.lines,
  });

  factory InvoicesControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return InvoicesControllerCreateRequest(
      permissions: json.containsKey("permissions")
          ? (json["permissions"] as List<Object?>).map((item) => item as String).toList()
          : null,
      orderId: json.containsKey("orderId") ? json["orderId"] as String : null,
      customerId: json.containsKey("customerId") ? json["customerId"] as String : null,
      customerName: json.containsKey("customerName") ? json["customerName"] as String : null,
      customerPhone: json.containsKey("customerPhone") ? json["customerPhone"] as String : null,
      currency: json.containsKey("currency") ? json["currency"] as String : null,
      fxRate: json.containsKey("fxRate") ? json["fxRate"] as String : null,
      invoiceDate: json.containsKey("invoiceDate") ? json["invoiceDate"] as String : null,
      dueDate: json.containsKey("dueDate") ? json["dueDate"] as String : null,
      deliveryMethod: json.containsKey("deliveryMethod")
          ? InvoicesControllerCreateRequestDeliveryMethod.fromJson(json["deliveryMethod"])
          : null,
      deliveryAddress: json.containsKey("deliveryAddress")
          ? json["deliveryAddress"] as String
          : null,
      deliveryFee: json.containsKey("deliveryFee") ? json["deliveryFee"] as String : null,
      discountAmount: json.containsKey("discountAmount") ? json["discountAmount"] as String : null,
      taxAmount: json.containsKey("taxAmount") ? json["taxAmount"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
      lines: json.containsKey("lines")
          ? (json["lines"] as List<Object?>)
                .map(
                  (item) => InvoicesControllerCreateRequestLinesItem.fromJson(
                    item as Map<String, Object?>,
                  ),
                )
                .toList()
          : null,
    );
  }

  final List<String>? permissions;

  final String? orderId;

  final String? customerId;

  final String? customerName;

  final String? customerPhone;

  final String? currency;

  final String? fxRate;

  final String? invoiceDate;

  final String? dueDate;

  final InvoicesControllerCreateRequestDeliveryMethod? deliveryMethod;

  final String? deliveryAddress;

  final String? deliveryFee;

  final String? discountAmount;

  final String? taxAmount;

  final String? note;

  final List<InvoicesControllerCreateRequestLinesItem>? lines;

  static const _knownKeys = <String>{
    "permissions",
    "orderId",
    "customerId",
    "customerName",
    "customerPhone",
    "currency",
    "fxRate",
    "invoiceDate",
    "dueDate",
    "deliveryMethod",
    "deliveryAddress",
    "deliveryFee",
    "discountAmount",
    "taxAmount",
    "note",
    "lines",
  };

  Map<String, Object?> toJson() => {
    if (this.permissions != null) "permissions": this.permissions?.map((item) => item).toList(),
    if (this.orderId != null) "orderId": this.orderId,
    if (this.customerId != null) "customerId": this.customerId,
    if (this.customerName != null) "customerName": this.customerName,
    if (this.customerPhone != null) "customerPhone": this.customerPhone,
    if (this.currency != null) "currency": this.currency,
    if (this.fxRate != null) "fxRate": this.fxRate,
    if (this.invoiceDate != null) "invoiceDate": this.invoiceDate,
    if (this.dueDate != null) "dueDate": this.dueDate,
    if (this.deliveryMethod != null) "deliveryMethod": this.deliveryMethod?.toJson(),
    if (this.deliveryAddress != null) "deliveryAddress": this.deliveryAddress,
    if (this.deliveryFee != null) "deliveryFee": this.deliveryFee,
    if (this.discountAmount != null) "discountAmount": this.discountAmount,
    if (this.taxAmount != null) "taxAmount": this.taxAmount,
    if (this.note != null) "note": this.note,
    if (this.lines != null) "lines": this.lines?.map((item) => item.toJson()).toList(),
  };
}
