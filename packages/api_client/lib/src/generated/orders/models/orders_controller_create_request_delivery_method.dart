enum OrdersControllerCreateRequestDeliveryMethodValue {
  pickup("PICKUP"),
  delivery("DELIVERY");

  const OrdersControllerCreateRequestDeliveryMethodValue(this.value);
  final String value;
}

sealed class OrdersControllerCreateRequestDeliveryMethod {
  const OrdersControllerCreateRequestDeliveryMethod();
  static const pickup = OrdersControllerCreateRequestDeliveryMethodKnown(
    OrdersControllerCreateRequestDeliveryMethodValue.pickup,
  );
  static const delivery = OrdersControllerCreateRequestDeliveryMethodKnown(
    OrdersControllerCreateRequestDeliveryMethodValue.delivery,
  );
  factory OrdersControllerCreateRequestDeliveryMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "OrdersControllerCreateRequestDeliveryMethod");
    }
    for (final value in OrdersControllerCreateRequestDeliveryMethodValue.values) {
      if (value.value == json) return OrdersControllerCreateRequestDeliveryMethodKnown(value);
    }
    return OrdersControllerCreateRequestDeliveryMethodUnknown(json);
  }
  String toJson();
}

final class OrdersControllerCreateRequestDeliveryMethodKnown
    extends OrdersControllerCreateRequestDeliveryMethod {
  const OrdersControllerCreateRequestDeliveryMethodKnown(this.value);
  final OrdersControllerCreateRequestDeliveryMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is OrdersControllerCreateRequestDeliveryMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(OrdersControllerCreateRequestDeliveryMethodKnown, value);
}

final class OrdersControllerCreateRequestDeliveryMethodUnknown
    extends OrdersControllerCreateRequestDeliveryMethod {
  const OrdersControllerCreateRequestDeliveryMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is OrdersControllerCreateRequestDeliveryMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(OrdersControllerCreateRequestDeliveryMethodUnknown, rawValue);
}
