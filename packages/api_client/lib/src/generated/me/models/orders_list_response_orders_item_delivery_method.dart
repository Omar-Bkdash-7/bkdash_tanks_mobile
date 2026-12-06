enum OrdersListResponseOrdersItemDeliveryMethodValue {
  pickup("PICKUP"),
  delivery("DELIVERY");

  const OrdersListResponseOrdersItemDeliveryMethodValue(this.value);
  final String value;
}

sealed class OrdersListResponseOrdersItemDeliveryMethod {
  const OrdersListResponseOrdersItemDeliveryMethod();
  static const pickup = OrdersListResponseOrdersItemDeliveryMethodKnown(
    OrdersListResponseOrdersItemDeliveryMethodValue.pickup,
  );
  static const delivery = OrdersListResponseOrdersItemDeliveryMethodKnown(
    OrdersListResponseOrdersItemDeliveryMethodValue.delivery,
  );
  factory OrdersListResponseOrdersItemDeliveryMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "OrdersListResponseOrdersItemDeliveryMethod");
    }
    for (final value in OrdersListResponseOrdersItemDeliveryMethodValue.values) {
      if (value.value == json) return OrdersListResponseOrdersItemDeliveryMethodKnown(value);
    }
    return OrdersListResponseOrdersItemDeliveryMethodUnknown(json);
  }
  String toJson();
}

final class OrdersListResponseOrdersItemDeliveryMethodKnown
    extends OrdersListResponseOrdersItemDeliveryMethod {
  const OrdersListResponseOrdersItemDeliveryMethodKnown(this.value);
  final OrdersListResponseOrdersItemDeliveryMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is OrdersListResponseOrdersItemDeliveryMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(OrdersListResponseOrdersItemDeliveryMethodKnown, value);
}

final class OrdersListResponseOrdersItemDeliveryMethodUnknown
    extends OrdersListResponseOrdersItemDeliveryMethod {
  const OrdersListResponseOrdersItemDeliveryMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is OrdersListResponseOrdersItemDeliveryMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(OrdersListResponseOrdersItemDeliveryMethodUnknown, rawValue);
}
