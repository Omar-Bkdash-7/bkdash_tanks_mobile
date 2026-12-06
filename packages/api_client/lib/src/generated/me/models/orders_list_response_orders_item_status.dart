enum OrdersListResponseOrdersItemStatusValue {
  draft("DRAFT"),
  requested("REQUESTED"),
  confirmed("CONFIRMED"),
  partiallyInvoiced("PARTIALLY_INVOICED"),
  invoiced("INVOICED"),
  cancelled("CANCELLED"),
  rejected("REJECTED");

  const OrdersListResponseOrdersItemStatusValue(this.value);
  final String value;
}

sealed class OrdersListResponseOrdersItemStatus {
  const OrdersListResponseOrdersItemStatus();
  static const draft = OrdersListResponseOrdersItemStatusKnown(
    OrdersListResponseOrdersItemStatusValue.draft,
  );
  static const requested = OrdersListResponseOrdersItemStatusKnown(
    OrdersListResponseOrdersItemStatusValue.requested,
  );
  static const confirmed = OrdersListResponseOrdersItemStatusKnown(
    OrdersListResponseOrdersItemStatusValue.confirmed,
  );
  static const partiallyInvoiced = OrdersListResponseOrdersItemStatusKnown(
    OrdersListResponseOrdersItemStatusValue.partiallyInvoiced,
  );
  static const invoiced = OrdersListResponseOrdersItemStatusKnown(
    OrdersListResponseOrdersItemStatusValue.invoiced,
  );
  static const cancelled = OrdersListResponseOrdersItemStatusKnown(
    OrdersListResponseOrdersItemStatusValue.cancelled,
  );
  static const rejected = OrdersListResponseOrdersItemStatusKnown(
    OrdersListResponseOrdersItemStatusValue.rejected,
  );
  factory OrdersListResponseOrdersItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "OrdersListResponseOrdersItemStatus");
    }
    for (final value in OrdersListResponseOrdersItemStatusValue.values) {
      if (value.value == json) return OrdersListResponseOrdersItemStatusKnown(value);
    }
    return OrdersListResponseOrdersItemStatusUnknown(json);
  }
  String toJson();
}

final class OrdersListResponseOrdersItemStatusKnown extends OrdersListResponseOrdersItemStatus {
  const OrdersListResponseOrdersItemStatusKnown(this.value);
  final OrdersListResponseOrdersItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is OrdersListResponseOrdersItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(OrdersListResponseOrdersItemStatusKnown, value);
}

final class OrdersListResponseOrdersItemStatusUnknown extends OrdersListResponseOrdersItemStatus {
  const OrdersListResponseOrdersItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is OrdersListResponseOrdersItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(OrdersListResponseOrdersItemStatusUnknown, rawValue);
}
