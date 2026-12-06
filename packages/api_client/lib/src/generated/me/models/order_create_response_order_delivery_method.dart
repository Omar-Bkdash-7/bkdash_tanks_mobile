enum OrderCreateResponseOrderDeliveryMethodValue {
  pickup("PICKUP"),
  delivery("DELIVERY");

  const OrderCreateResponseOrderDeliveryMethodValue(this.value);
  final String value;
}

sealed class OrderCreateResponseOrderDeliveryMethod {
  const OrderCreateResponseOrderDeliveryMethod();
  static const pickup = OrderCreateResponseOrderDeliveryMethodKnown(
    OrderCreateResponseOrderDeliveryMethodValue.pickup,
  );
  static const delivery = OrderCreateResponseOrderDeliveryMethodKnown(
    OrderCreateResponseOrderDeliveryMethodValue.delivery,
  );
  factory OrderCreateResponseOrderDeliveryMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "OrderCreateResponseOrderDeliveryMethod");
    }
    for (final value in OrderCreateResponseOrderDeliveryMethodValue.values) {
      if (value.value == json) return OrderCreateResponseOrderDeliveryMethodKnown(value);
    }
    return OrderCreateResponseOrderDeliveryMethodUnknown(json);
  }
  String toJson();
}

final class OrderCreateResponseOrderDeliveryMethodKnown
    extends OrderCreateResponseOrderDeliveryMethod {
  const OrderCreateResponseOrderDeliveryMethodKnown(this.value);
  final OrderCreateResponseOrderDeliveryMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is OrderCreateResponseOrderDeliveryMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(OrderCreateResponseOrderDeliveryMethodKnown, value);
}

final class OrderCreateResponseOrderDeliveryMethodUnknown
    extends OrderCreateResponseOrderDeliveryMethod {
  const OrderCreateResponseOrderDeliveryMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is OrderCreateResponseOrderDeliveryMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(OrderCreateResponseOrderDeliveryMethodUnknown, rawValue);
}
