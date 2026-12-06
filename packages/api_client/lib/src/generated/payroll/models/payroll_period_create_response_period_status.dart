enum PayrollPeriodCreateResponsePeriodStatusValue {
  draft("DRAFT"),
  calculated("CALCULATED"),
  approved("APPROVED"),
  paid("PAID"),
  cancelled("CANCELLED");

  const PayrollPeriodCreateResponsePeriodStatusValue(this.value);
  final String value;
}

sealed class PayrollPeriodCreateResponsePeriodStatus {
  const PayrollPeriodCreateResponsePeriodStatus();
  static const draft = PayrollPeriodCreateResponsePeriodStatusKnown(
    PayrollPeriodCreateResponsePeriodStatusValue.draft,
  );
  static const calculated = PayrollPeriodCreateResponsePeriodStatusKnown(
    PayrollPeriodCreateResponsePeriodStatusValue.calculated,
  );
  static const approved = PayrollPeriodCreateResponsePeriodStatusKnown(
    PayrollPeriodCreateResponsePeriodStatusValue.approved,
  );
  static const paid = PayrollPeriodCreateResponsePeriodStatusKnown(
    PayrollPeriodCreateResponsePeriodStatusValue.paid,
  );
  static const cancelled = PayrollPeriodCreateResponsePeriodStatusKnown(
    PayrollPeriodCreateResponsePeriodStatusValue.cancelled,
  );
  factory PayrollPeriodCreateResponsePeriodStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollPeriodCreateResponsePeriodStatus");
    }
    for (final value in PayrollPeriodCreateResponsePeriodStatusValue.values) {
      if (value.value == json) return PayrollPeriodCreateResponsePeriodStatusKnown(value);
    }
    return PayrollPeriodCreateResponsePeriodStatusUnknown(json);
  }
  String toJson();
}

final class PayrollPeriodCreateResponsePeriodStatusKnown
    extends PayrollPeriodCreateResponsePeriodStatus {
  const PayrollPeriodCreateResponsePeriodStatusKnown(this.value);
  final PayrollPeriodCreateResponsePeriodStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodCreateResponsePeriodStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollPeriodCreateResponsePeriodStatusKnown, value);
}

final class PayrollPeriodCreateResponsePeriodStatusUnknown
    extends PayrollPeriodCreateResponsePeriodStatus {
  const PayrollPeriodCreateResponsePeriodStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodCreateResponsePeriodStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollPeriodCreateResponsePeriodStatusUnknown, rawValue);
}
