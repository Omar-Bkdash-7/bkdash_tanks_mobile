enum OrdersListResponseOrdersItemSourceValue {
  staff("STAFF"),
  customerApp("CUSTOMER_APP");

  const OrdersListResponseOrdersItemSourceValue(this.value);
  final String value;
}

sealed class OrdersListResponseOrdersItemSource {
  const OrdersListResponseOrdersItemSource();
  static const staff = OrdersListResponseOrdersItemSourceKnown(
    OrdersListResponseOrdersItemSourceValue.staff,
  );
  static const customerApp = OrdersListResponseOrdersItemSourceKnown(
    OrdersListResponseOrdersItemSourceValue.customerApp,
  );
  factory OrdersListResponseOrdersItemSource.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "OrdersListResponseOrdersItemSource");
    }
    for (final value in OrdersListResponseOrdersItemSourceValue.values) {
      if (value.value == json) return OrdersListResponseOrdersItemSourceKnown(value);
    }
    return OrdersListResponseOrdersItemSourceUnknown(json);
  }
  String toJson();
}

final class OrdersListResponseOrdersItemSourceKnown extends OrdersListResponseOrdersItemSource {
  const OrdersListResponseOrdersItemSourceKnown(this.value);
  final OrdersListResponseOrdersItemSourceValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is OrdersListResponseOrdersItemSourceKnown && other.value == value;
  @override
  int get hashCode => Object.hash(OrdersListResponseOrdersItemSourceKnown, value);
}

final class OrdersListResponseOrdersItemSourceUnknown extends OrdersListResponseOrdersItemSource {
  const OrdersListResponseOrdersItemSourceUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is OrdersListResponseOrdersItemSourceUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(OrdersListResponseOrdersItemSourceUnknown, rawValue);
}
