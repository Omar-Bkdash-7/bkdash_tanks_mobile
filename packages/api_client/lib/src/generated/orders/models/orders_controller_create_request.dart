import 'orders_controller_create_request_delivery_method.dart';
import 'orders_controller_create_request_lines_item.dart';

class OrdersControllerCreateRequest {
  const OrdersControllerCreateRequest({
    required this.customerId,
    required this.currency,
    this.fxRate,
    this.orderDate,
    this.requestedDeliveryDate,
    required this.deliveryMethod,
    this.deliveryAddress,
    this.deliveryContactName,
    this.deliveryContactPhone,
    this.deliveryFee,
    this.discountAmount,
    this.taxAmount,
    this.customerNote,
    this.internalNote,
    required this.lines,
  });

  factory OrdersControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return OrdersControllerCreateRequest(
      customerId: json["customerId"] as String,
      currency: json["currency"] as String,
      fxRate: json.containsKey("fxRate") ? json["fxRate"] as String : null,
      orderDate: json.containsKey("orderDate") ? json["orderDate"] as String : null,
      requestedDeliveryDate: json.containsKey("requestedDeliveryDate")
          ? json["requestedDeliveryDate"] as String
          : null,
      deliveryMethod: OrdersControllerCreateRequestDeliveryMethod.fromJson(json["deliveryMethod"]),
      deliveryAddress: json.containsKey("deliveryAddress")
          ? json["deliveryAddress"] as String
          : null,
      deliveryContactName: json.containsKey("deliveryContactName")
          ? json["deliveryContactName"] as String
          : null,
      deliveryContactPhone: json.containsKey("deliveryContactPhone")
          ? json["deliveryContactPhone"] as String
          : null,
      deliveryFee: json.containsKey("deliveryFee") ? json["deliveryFee"] as String : null,
      discountAmount: json.containsKey("discountAmount") ? json["discountAmount"] as String : null,
      taxAmount: json.containsKey("taxAmount") ? json["taxAmount"] as String : null,
      customerNote: json.containsKey("customerNote") ? json["customerNote"] as String : null,
      internalNote: json.containsKey("internalNote") ? json["internalNote"] as String : null,
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) => OrdersControllerCreateRequestLinesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
    );
  }

  final String customerId;

  final String currency;

  final String? fxRate;

  final String? orderDate;

  final String? requestedDeliveryDate;

  final OrdersControllerCreateRequestDeliveryMethod deliveryMethod;

  final String? deliveryAddress;

  final String? deliveryContactName;

  final String? deliveryContactPhone;

  final String? deliveryFee;

  final String? discountAmount;

  final String? taxAmount;

  final String? customerNote;

  final String? internalNote;

  final List<OrdersControllerCreateRequestLinesItem> lines;

  static const _knownKeys = <String>{
    "customerId",
    "currency",
    "fxRate",
    "orderDate",
    "requestedDeliveryDate",
    "deliveryMethod",
    "deliveryAddress",
    "deliveryContactName",
    "deliveryContactPhone",
    "deliveryFee",
    "discountAmount",
    "taxAmount",
    "customerNote",
    "internalNote",
    "lines",
  };

  Map<String, Object?> toJson() => {
    "customerId": this.customerId,
    "currency": this.currency,
    if (this.fxRate != null) "fxRate": this.fxRate,
    if (this.orderDate != null) "orderDate": this.orderDate,
    if (this.requestedDeliveryDate != null) "requestedDeliveryDate": this.requestedDeliveryDate,
    "deliveryMethod": this.deliveryMethod.toJson(),
    if (this.deliveryAddress != null) "deliveryAddress": this.deliveryAddress,
    if (this.deliveryContactName != null) "deliveryContactName": this.deliveryContactName,
    if (this.deliveryContactPhone != null) "deliveryContactPhone": this.deliveryContactPhone,
    if (this.deliveryFee != null) "deliveryFee": this.deliveryFee,
    if (this.discountAmount != null) "discountAmount": this.discountAmount,
    if (this.taxAmount != null) "taxAmount": this.taxAmount,
    if (this.customerNote != null) "customerNote": this.customerNote,
    if (this.internalNote != null) "internalNote": this.internalNote,
    "lines": this.lines.map((item) => item.toJson()).toList(),
  };
}
