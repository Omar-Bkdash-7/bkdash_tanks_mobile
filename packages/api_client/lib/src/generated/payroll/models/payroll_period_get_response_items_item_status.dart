enum PayrollPeriodGetResponseItemsItemStatusValue {
  pending("PENDING"),
  paid("PAID");

  const PayrollPeriodGetResponseItemsItemStatusValue(this.value);
  final String value;
}

sealed class PayrollPeriodGetResponseItemsItemStatus {
  const PayrollPeriodGetResponseItemsItemStatus();
  static const pending = PayrollPeriodGetResponseItemsItemStatusKnown(
    PayrollPeriodGetResponseItemsItemStatusValue.pending,
  );
  static const paid = PayrollPeriodGetResponseItemsItemStatusKnown(
    PayrollPeriodGetResponseItemsItemStatusValue.paid,
  );
  factory PayrollPeriodGetResponseItemsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollPeriodGetResponseItemsItemStatus");
    }
    for (final value in PayrollPeriodGetResponseItemsItemStatusValue.values) {
      if (value.value == json) return PayrollPeriodGetResponseItemsItemStatusKnown(value);
    }
    return PayrollPeriodGetResponseItemsItemStatusUnknown(json);
  }
  String toJson();
}

final class PayrollPeriodGetResponseItemsItemStatusKnown
    extends PayrollPeriodGetResponseItemsItemStatus {
  const PayrollPeriodGetResponseItemsItemStatusKnown(this.value);
  final PayrollPeriodGetResponseItemsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodGetResponseItemsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollPeriodGetResponseItemsItemStatusKnown, value);
}

final class PayrollPeriodGetResponseItemsItemStatusUnknown
    extends PayrollPeriodGetResponseItemsItemStatus {
  const PayrollPeriodGetResponseItemsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodGetResponseItemsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollPeriodGetResponseItemsItemStatusUnknown, rawValue);
}
