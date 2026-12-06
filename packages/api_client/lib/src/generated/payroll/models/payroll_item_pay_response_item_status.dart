enum PayrollItemPayResponseItemStatusValue {
  pending("PENDING"),
  paid("PAID");

  const PayrollItemPayResponseItemStatusValue(this.value);
  final String value;
}

sealed class PayrollItemPayResponseItemStatus {
  const PayrollItemPayResponseItemStatus();
  static const pending = PayrollItemPayResponseItemStatusKnown(
    PayrollItemPayResponseItemStatusValue.pending,
  );
  static const paid = PayrollItemPayResponseItemStatusKnown(
    PayrollItemPayResponseItemStatusValue.paid,
  );
  factory PayrollItemPayResponseItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollItemPayResponseItemStatus");
    }
    for (final value in PayrollItemPayResponseItemStatusValue.values) {
      if (value.value == json) return PayrollItemPayResponseItemStatusKnown(value);
    }
    return PayrollItemPayResponseItemStatusUnknown(json);
  }
  String toJson();
}

final class PayrollItemPayResponseItemStatusKnown extends PayrollItemPayResponseItemStatus {
  const PayrollItemPayResponseItemStatusKnown(this.value);
  final PayrollItemPayResponseItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollItemPayResponseItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollItemPayResponseItemStatusKnown, value);
}

final class PayrollItemPayResponseItemStatusUnknown extends PayrollItemPayResponseItemStatus {
  const PayrollItemPayResponseItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollItemPayResponseItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollItemPayResponseItemStatusUnknown, rawValue);
}
