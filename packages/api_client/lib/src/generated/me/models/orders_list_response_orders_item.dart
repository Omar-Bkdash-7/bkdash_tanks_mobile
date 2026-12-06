import 'orders_list_response_orders_item_delivery_method.dart';
import 'orders_list_response_orders_item_lines_item.dart';
import 'orders_list_response_orders_item_reservation_status.dart';
import 'orders_list_response_orders_item_source.dart';
import 'orders_list_response_orders_item_status.dart';

class OrdersListResponseOrdersItem {
  const OrdersListResponseOrdersItem({
    required this.orderId,
    required this.orderNo,
    required this.customerId,
    required this.status,
    required this.source,
    required this.reservationStatus,
    required this.currency,
    required this.fxRate,
    required this.orderDate,
    required this.requestedDeliveryDate,
    required this.deliveryMethod,
    required this.deliveryAddress,
    required this.deliveryContactName,
    required this.deliveryContactPhone,
    required this.deliveryFee,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.total,
    required this.totalBase,
    required this.customerNote,
    required this.internalNote,
    required this.rejectReason,
    required this.version,
    required this.lines,
  });

  factory OrdersListResponseOrdersItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("requestedDeliveryDate")) {
      throw ArgumentError("Missing required property: requestedDeliveryDate");
    }
    if (!json.containsKey("deliveryAddress")) {
      throw ArgumentError("Missing required property: deliveryAddress");
    }
    if (!json.containsKey("deliveryContactName")) {
      throw ArgumentError("Missing required property: deliveryContactName");
    }
    if (!json.containsKey("deliveryContactPhone")) {
      throw ArgumentError("Missing required property: deliveryContactPhone");
    }
    if (!json.containsKey("customerNote")) {
      throw ArgumentError("Missing required property: customerNote");
    }
    if (!json.containsKey("internalNote")) {
      throw ArgumentError("Missing required property: internalNote");
    }
    if (!json.containsKey("rejectReason")) {
      throw ArgumentError("Missing required property: rejectReason");
    }
    return OrdersListResponseOrdersItem(
      orderId: json["orderId"] as String,
      orderNo: json["orderNo"] as String,
      customerId: json["customerId"] as String,
      status: OrdersListResponseOrdersItemStatus.fromJson(json["status"]),
      source: OrdersListResponseOrdersItemSource.fromJson(json["source"]),
      reservationStatus: OrdersListResponseOrdersItemReservationStatus.fromJson(
        json["reservationStatus"],
      ),
      currency: json["currency"] as String,
      fxRate: json["fxRate"] as String,
      orderDate: json["orderDate"] as String,
      requestedDeliveryDate: json["requestedDeliveryDate"] as String?,
      deliveryMethod: OrdersListResponseOrdersItemDeliveryMethod.fromJson(json["deliveryMethod"]),
      deliveryAddress: json["deliveryAddress"] as String?,
      deliveryContactName: json["deliveryContactName"] as String?,
      deliveryContactPhone: json["deliveryContactPhone"] as String?,
      deliveryFee: json["deliveryFee"] as String,
      subtotal: json["subtotal"] as String,
      discountAmount: json["discountAmount"] as String,
      taxAmount: json["taxAmount"] as String,
      total: json["total"] as String,
      totalBase: json["totalBase"] as String,
      customerNote: json["customerNote"] as String?,
      internalNote: json["internalNote"] as String?,
      rejectReason: json["rejectReason"] as String?,
      version: _readJsonInteger(json["version"]),
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) => OrdersListResponseOrdersItemLinesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
    );
  }

  final String orderId;

  final String orderNo;

  final String customerId;

  final OrdersListResponseOrdersItemStatus status;

  final OrdersListResponseOrdersItemSource source;

  final OrdersListResponseOrdersItemReservationStatus reservationStatus;

  final String currency;

  final String fxRate;

  final String orderDate;

  final String? requestedDeliveryDate;

  final OrdersListResponseOrdersItemDeliveryMethod deliveryMethod;

  final String? deliveryAddress;

  final String? deliveryContactName;

  final String? deliveryContactPhone;

  final String deliveryFee;

  final String subtotal;

  final String discountAmount;

  final String taxAmount;

  final String total;

  final String totalBase;

  final String? customerNote;

  final String? internalNote;

  final String? rejectReason;

  final int version;

  final List<OrdersListResponseOrdersItemLinesItem> lines;

  static const _knownKeys = <String>{
    "orderId",
    "orderNo",
    "customerId",
    "status",
    "source",
    "reservationStatus",
    "currency",
    "fxRate",
    "orderDate",
    "requestedDeliveryDate",
    "deliveryMethod",
    "deliveryAddress",
    "deliveryContactName",
    "deliveryContactPhone",
    "deliveryFee",
    "subtotal",
    "discountAmount",
    "taxAmount",
    "total",
    "totalBase",
    "customerNote",
    "internalNote",
    "rejectReason",
    "version",
    "lines",
  };

  Map<String, Object?> toJson() => {
    "orderId": this.orderId,
    "orderNo": this.orderNo,
    "customerId": this.customerId,
    "status": this.status.toJson(),
    "source": this.source.toJson(),
    "reservationStatus": this.reservationStatus.toJson(),
    "currency": this.currency,
    "fxRate": this.fxRate,
    "orderDate": this.orderDate,
    "requestedDeliveryDate": this.requestedDeliveryDate,
    "deliveryMethod": this.deliveryMethod.toJson(),
    "deliveryAddress": this.deliveryAddress,
    "deliveryContactName": this.deliveryContactName,
    "deliveryContactPhone": this.deliveryContactPhone,
    "deliveryFee": this.deliveryFee,
    "subtotal": this.subtotal,
    "discountAmount": this.discountAmount,
    "taxAmount": this.taxAmount,
    "total": this.total,
    "totalBase": this.totalBase,
    "customerNote": this.customerNote,
    "internalNote": this.internalNote,
    "rejectReason": this.rejectReason,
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
