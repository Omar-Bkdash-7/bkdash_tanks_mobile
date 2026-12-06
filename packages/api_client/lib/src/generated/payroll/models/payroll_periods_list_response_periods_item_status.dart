enum PayrollPeriodsListResponsePeriodsItemStatusValue {
  draft("DRAFT"),
  calculated("CALCULATED"),
  approved("APPROVED"),
  paid("PAID"),
  cancelled("CANCELLED");

  const PayrollPeriodsListResponsePeriodsItemStatusValue(this.value);
  final String value;
}

sealed class PayrollPeriodsListResponsePeriodsItemStatus {
  const PayrollPeriodsListResponsePeriodsItemStatus();
  static const draft = PayrollPeriodsListResponsePeriodsItemStatusKnown(
    PayrollPeriodsListResponsePeriodsItemStatusValue.draft,
  );
  static const calculated = PayrollPeriodsListResponsePeriodsItemStatusKnown(
    PayrollPeriodsListResponsePeriodsItemStatusValue.calculated,
  );
  static const approved = PayrollPeriodsListResponsePeriodsItemStatusKnown(
    PayrollPeriodsListResponsePeriodsItemStatusValue.approved,
  );
  static const paid = PayrollPeriodsListResponsePeriodsItemStatusKnown(
    PayrollPeriodsListResponsePeriodsItemStatusValue.paid,
  );
  static const cancelled = PayrollPeriodsListResponsePeriodsItemStatusKnown(
    PayrollPeriodsListResponsePeriodsItemStatusValue.cancelled,
  );
  factory PayrollPeriodsListResponsePeriodsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PayrollPeriodsListResponsePeriodsItemStatus");
    }
    for (final value in PayrollPeriodsListResponsePeriodsItemStatusValue.values) {
      if (value.value == json) return PayrollPeriodsListResponsePeriodsItemStatusKnown(value);
    }
    return PayrollPeriodsListResponsePeriodsItemStatusUnknown(json);
  }
  String toJson();
}

final class PayrollPeriodsListResponsePeriodsItemStatusKnown
    extends PayrollPeriodsListResponsePeriodsItemStatus {
  const PayrollPeriodsListResponsePeriodsItemStatusKnown(this.value);
  final PayrollPeriodsListResponsePeriodsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodsListResponsePeriodsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PayrollPeriodsListResponsePeriodsItemStatusKnown, value);
}

final class PayrollPeriodsListResponsePeriodsItemStatusUnknown
    extends PayrollPeriodsListResponsePeriodsItemStatus {
  const PayrollPeriodsListResponsePeriodsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PayrollPeriodsListResponsePeriodsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PayrollPeriodsListResponsePeriodsItemStatusUnknown, rawValue);
}
