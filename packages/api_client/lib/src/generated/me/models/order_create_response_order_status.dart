enum OrderCreateResponseOrderStatusValue {
  draft("DRAFT"),
  requested("REQUESTED"),
  confirmed("CONFIRMED"),
  partiallyInvoiced("PARTIALLY_INVOICED"),
  invoiced("INVOICED"),
  cancelled("CANCELLED"),
  rejected("REJECTED");

  const OrderCreateResponseOrderStatusValue(this.value);
  final String value;
}

sealed class OrderCreateResponseOrderStatus {
  const OrderCreateResponseOrderStatus();
  static const draft = OrderCreateResponseOrderStatusKnown(
    OrderCreateResponseOrderStatusValue.draft,
  );
  static const requested = OrderCreateResponseOrderStatusKnown(
    OrderCreateResponseOrderStatusValue.requested,
  );
  static const confirmed = OrderCreateResponseOrderStatusKnown(
    OrderCreateResponseOrderStatusValue.confirmed,
  );
  static const partiallyInvoiced = OrderCreateResponseOrderStatusKnown(
    OrderCreateResponseOrderStatusValue.partiallyInvoiced,
  );
  static const invoiced = OrderCreateResponseOrderStatusKnown(
    OrderCreateResponseOrderStatusValue.invoiced,
  );
  static const cancelled = OrderCreateResponseOrderStatusKnown(
    OrderCreateResponseOrderStatusValue.cancelled,
  );
  static const rejected = OrderCreateResponseOrderStatusKnown(
    OrderCreateResponseOrderStatusValue.rejected,
  );
  factory OrderCreateResponseOrderStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "OrderCreateResponseOrderStatus");
    }
    for (final value in OrderCreateResponseOrderStatusValue.values) {
      if (value.value == json) return OrderCreateResponseOrderStatusKnown(value);
    }
    return OrderCreateResponseOrderStatusUnknown(json);
  }
  String toJson();
}

final class OrderCreateResponseOrderStatusKnown extends OrderCreateResponseOrderStatus {
  const OrderCreateResponseOrderStatusKnown(this.value);
  final OrderCreateResponseOrderStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is OrderCreateResponseOrderStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(OrderCreateResponseOrderStatusKnown, value);
}

final class OrderCreateResponseOrderStatusUnknown extends OrderCreateResponseOrderStatus {
  const OrderCreateResponseOrderStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is OrderCreateResponseOrderStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(OrderCreateResponseOrderStatusUnknown, rawValue);
}
