enum PayrollPeriodGetResponsePeriodStatusValue {
  draft("DRAFT"),
  calculated("CALCULATED"),
  approved("APPROVED"),
  paid("PAID"),
  cancelled("CANCELLED");

  const PayrollPeriodGetResponsePeriodStatusValue(this.value);
  final String value;
}

sealed class PayrollPeriodGetResponsePeriodStatus {
  const PayrollPeriodGetResponsePeriodStatus();
  static const draft = PayrollPeriodGetResponsePeriodStatusKnown(
    PayrollPeriodGetResponsePeriodStatusValue.draft,
  );
  static const calculated = PayrollPeriodGetResponsePeriodStatusKnown(
    PayrollPeriodGetResponsePeriodStatusValue.calculated,
  );
  static const approved = PayrollPeriodGetResponsePeriodStatusKnown(
    PayrollPeriodGetResponsePeriodStatusValue.approved,
  );
  static const paid = PayrollPeriodGetResponsePeriodStatusKnown(
    PayrollPeriodGetResponsePeriodStatusValue.paid,
  );
  static const cancelled = PayrollPeriodGetResponsePeriodStatusKnown(
    PayrollPeriodGetResponsePeriodStatusValue.cancelled,
  );
  factory PayrollPeriodGetResponsePeriodStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollPeriodGetResponsePeriodStatus");
    }
    for (final value in PayrollPeriodGetResponsePeriodStatusValue.values) {
      if (value.value == json) return PayrollPeriodGetResponsePeriodStatusKnown(value);
    }
    return PayrollPeriodGetResponsePeriodStatusUnknown(json);
  }
  String toJson();
}

final class PayrollPeriodGetResponsePeriodStatusKnown extends PayrollPeriodGetResponsePeriodStatus {
  const PayrollPeriodGetResponsePeriodStatusKnown(this.value);
  final PayrollPeriodGetResponsePeriodStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodGetResponsePeriodStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollPeriodGetResponsePeriodStatusKnown, value);
}

final class PayrollPeriodGetResponsePeriodStatusUnknown
    extends PayrollPeriodGetResponsePeriodStatus {
  const PayrollPeriodGetResponsePeriodStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodGetResponsePeriodStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollPeriodGetResponsePeriodStatusUnknown, rawValue);
}
