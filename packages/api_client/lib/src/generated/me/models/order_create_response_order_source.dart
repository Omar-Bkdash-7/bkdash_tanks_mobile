enum OrderCreateResponseOrderSourceValue {
  staff("STAFF"),
  customerApp("CUSTOMER_APP");

  const OrderCreateResponseOrderSourceValue(this.value);
  final String value;
}

sealed class OrderCreateResponseOrderSource {
  const OrderCreateResponseOrderSource();
  static const staff = OrderCreateResponseOrderSourceKnown(
    OrderCreateResponseOrderSourceValue.staff,
  );
  static const customerApp = OrderCreateResponseOrderSourceKnown(
    OrderCreateResponseOrderSourceValue.customerApp,
  );
  factory OrderCreateResponseOrderSource.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "OrderCreateResponseOrderSource");
    }
    for (final value in OrderCreateResponseOrderSourceValue.values) {
      if (value.value == json) return OrderCreateResponseOrderSourceKnown(value);
    }
    return OrderCreateResponseOrderSourceUnknown(json);
  }
  String toJson();
}

final class OrderCreateResponseOrderSourceKnown extends OrderCreateResponseOrderSource {
  const OrderCreateResponseOrderSourceKnown(this.value);
  final OrderCreateResponseOrderSourceValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is OrderCreateResponseOrderSourceKnown && other.value == value;
  @override
  int get hashCode => Object.hash(OrderCreateResponseOrderSourceKnown, value);
}

final class OrderCreateResponseOrderSourceUnknown extends OrderCreateResponseOrderSource {
  const OrderCreateResponseOrderSourceUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is OrderCreateResponseOrderSourceUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(OrderCreateResponseOrderSourceUnknown, rawValue);
}
