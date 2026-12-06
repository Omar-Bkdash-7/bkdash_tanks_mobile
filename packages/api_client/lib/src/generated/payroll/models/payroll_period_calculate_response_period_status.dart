enum PayrollPeriodCalculateResponsePeriodStatusValue {
  draft("DRAFT"),
  calculated("CALCULATED"),
  approved("APPROVED"),
  paid("PAID"),
  cancelled("CANCELLED");

  const PayrollPeriodCalculateResponsePeriodStatusValue(this.value);
  final String value;
}

sealed class PayrollPeriodCalculateResponsePeriodStatus {
  const PayrollPeriodCalculateResponsePeriodStatus();
  static const draft = PayrollPeriodCalculateResponsePeriodStatusKnown(
    PayrollPeriodCalculateResponsePeriodStatusValue.draft,
  );
  static const calculated = PayrollPeriodCalculateResponsePeriodStatusKnown(
    PayrollPeriodCalculateResponsePeriodStatusValue.calculated,
  );
  static const approved = PayrollPeriodCalculateResponsePeriodStatusKnown(
    PayrollPeriodCalculateResponsePeriodStatusValue.approved,
  );
  static const paid = PayrollPeriodCalculateResponsePeriodStatusKnown(
    PayrollPeriodCalculateResponsePeriodStatusValue.paid,
  );
  static const cancelled = PayrollPeriodCalculateResponsePeriodStatusKnown(
    PayrollPeriodCalculateResponsePeriodStatusValue.cancelled,
  );
  factory PayrollPeriodCalculateResponsePeriodStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollPeriodCalculateResponsePeriodStatus");
    }
    for (final value in PayrollPeriodCalculateResponsePeriodStatusValue.values) {
      if (value.value == json) return PayrollPeriodCalculateResponsePeriodStatusKnown(value);
    }
    return PayrollPeriodCalculateResponsePeriodStatusUnknown(json);
  }
  String toJson();
}

final class PayrollPeriodCalculateResponsePeriodStatusKnown
    extends PayrollPeriodCalculateResponsePeriodStatus {
  const PayrollPeriodCalculateResponsePeriodStatusKnown(this.value);
  final PayrollPeriodCalculateResponsePeriodStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodCalculateResponsePeriodStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollPeriodCalculateResponsePeriodStatusKnown, value);
}

final class PayrollPeriodCalculateResponsePeriodStatusUnknown
    extends PayrollPeriodCalculateResponsePeriodStatus {
  const PayrollPeriodCalculateResponsePeriodStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodCalculateResponsePeriodStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollPeriodCalculateResponsePeriodStatusUnknown, rawValue);
}
