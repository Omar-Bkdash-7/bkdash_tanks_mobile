enum OrderCreateResponseOrderReservationStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const OrderCreateResponseOrderReservationStatusValue(this.value);
  final String value;
}

sealed class OrderCreateResponseOrderReservationStatus {
  const OrderCreateResponseOrderReservationStatus();
  static const notRequired = OrderCreateResponseOrderReservationStatusKnown(
    OrderCreateResponseOrderReservationStatusValue.notRequired,
  );
  static const pending = OrderCreateResponseOrderReservationStatusKnown(
    OrderCreateResponseOrderReservationStatusValue.pending,
  );
  static const applied = OrderCreateResponseOrderReservationStatusKnown(
    OrderCreateResponseOrderReservationStatusValue.applied,
  );
  static const failed = OrderCreateResponseOrderReservationStatusKnown(
    OrderCreateResponseOrderReservationStatusValue.failed,
  );
  factory OrderCreateResponseOrderReservationStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "OrderCreateResponseOrderReservationStatus");
    }
    for (final value in OrderCreateResponseOrderReservationStatusValue.values) {
      if (value.value == json) return OrderCreateResponseOrderReservationStatusKnown(value);
    }
    return OrderCreateResponseOrderReservationStatusUnknown(json);
  }
  String toJson();
}

final class OrderCreateResponseOrderReservationStatusKnown
    extends OrderCreateResponseOrderReservationStatus {
  const OrderCreateResponseOrderReservationStatusKnown(this.value);
  final OrderCreateResponseOrderReservationStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is OrderCreateResponseOrderReservationStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(OrderCreateResponseOrderReservationStatusKnown, value);
}

final class OrderCreateResponseOrderReservationStatusUnknown
    extends OrderCreateResponseOrderReservationStatus {
  const OrderCreateResponseOrderReservationStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is OrderCreateResponseOrderReservationStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(OrderCreateResponseOrderReservationStatusUnknown, rawValue);
}
