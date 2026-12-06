enum OrdersListResponseOrdersItemReservationStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const OrdersListResponseOrdersItemReservationStatusValue(this.value);
  final String value;
}

sealed class OrdersListResponseOrdersItemReservationStatus {
  const OrdersListResponseOrdersItemReservationStatus();
  static const notRequired = OrdersListResponseOrdersItemReservationStatusKnown(
    OrdersListResponseOrdersItemReservationStatusValue.notRequired,
  );
  static const pending = OrdersListResponseOrdersItemReservationStatusKnown(
    OrdersListResponseOrdersItemReservationStatusValue.pending,
  );
  static const applied = OrdersListResponseOrdersItemReservationStatusKnown(
    OrdersListResponseOrdersItemReservationStatusValue.applied,
  );
  static const failed = OrdersListResponseOrdersItemReservationStatusKnown(
    OrdersListResponseOrdersItemReservationStatusValue.failed,
  );
  factory OrdersListResponseOrdersItemReservationStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "OrdersListResponseOrdersItemReservationStatus");
    }
    for (final value in OrdersListResponseOrdersItemReservationStatusValue.values) {
      if (value.value == json) return OrdersListResponseOrdersItemReservationStatusKnown(value);
    }
    return OrdersListResponseOrdersItemReservationStatusUnknown(json);
  }
  String toJson();
}

final class OrdersListResponseOrdersItemReservationStatusKnown
    extends OrdersListResponseOrdersItemReservationStatus {
  const OrdersListResponseOrdersItemReservationStatusKnown(this.value);
  final OrdersListResponseOrdersItemReservationStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is OrdersListResponseOrdersItemReservationStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(OrdersListResponseOrdersItemReservationStatusKnown, value);
}

final class OrdersListResponseOrdersItemReservationStatusUnknown
    extends OrdersListResponseOrdersItemReservationStatus {
  const OrdersListResponseOrdersItemReservationStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is OrdersListResponseOrdersItemReservationStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(OrdersListResponseOrdersItemReservationStatusUnknown, rawValue);
}
