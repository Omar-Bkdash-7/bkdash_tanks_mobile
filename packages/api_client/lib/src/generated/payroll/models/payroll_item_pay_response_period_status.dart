enum PayrollItemPayResponsePeriodStatusValue {
  draft("DRAFT"),
  calculated("CALCULATED"),
  approved("APPROVED"),
  paid("PAID"),
  cancelled("CANCELLED");

  const PayrollItemPayResponsePeriodStatusValue(this.value);
  final String value;
}

sealed class PayrollItemPayResponsePeriodStatus {
  const PayrollItemPayResponsePeriodStatus();
  static const draft = PayrollItemPayResponsePeriodStatusKnown(
    PayrollItemPayResponsePeriodStatusValue.draft,
  );
  static const calculated = PayrollItemPayResponsePeriodStatusKnown(
    PayrollItemPayResponsePeriodStatusValue.calculated,
  );
  static const approved = PayrollItemPayResponsePeriodStatusKnown(
    PayrollItemPayResponsePeriodStatusValue.approved,
  );
  static const paid = PayrollItemPayResponsePeriodStatusKnown(
    PayrollItemPayResponsePeriodStatusValue.paid,
  );
  static const cancelled = PayrollItemPayResponsePeriodStatusKnown(
    PayrollItemPayResponsePeriodStatusValue.cancelled,
  );
  factory PayrollItemPayResponsePeriodStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollItemPayResponsePeriodStatus");
    }
    for (final value in PayrollItemPayResponsePeriodStatusValue.values) {
      if (value.value == json) return PayrollItemPayResponsePeriodStatusKnown(value);
    }
    return PayrollItemPayResponsePeriodStatusUnknown(json);
  }
  String toJson();
}

final class PayrollItemPayResponsePeriodStatusKnown extends PayrollItemPayResponsePeriodStatus {
  const PayrollItemPayResponsePeriodStatusKnown(this.value);
  final PayrollItemPayResponsePeriodStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollItemPayResponsePeriodStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollItemPayResponsePeriodStatusKnown, value);
}

final class PayrollItemPayResponsePeriodStatusUnknown extends PayrollItemPayResponsePeriodStatus {
  const PayrollItemPayResponsePeriodStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollItemPayResponsePeriodStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollItemPayResponsePeriodStatusUnknown, rawValue);
}
