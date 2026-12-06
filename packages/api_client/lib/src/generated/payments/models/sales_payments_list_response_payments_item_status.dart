enum SalesPaymentsListResponsePaymentsItemStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const SalesPaymentsListResponsePaymentsItemStatusValue(this.value);
  final String value;
}

sealed class SalesPaymentsListResponsePaymentsItemStatus {
  const SalesPaymentsListResponsePaymentsItemStatus();
  static const confirmed = SalesPaymentsListResponsePaymentsItemStatusKnown(
    SalesPaymentsListResponsePaymentsItemStatusValue.confirmed,
  );
  static const voided = SalesPaymentsListResponsePaymentsItemStatusKnown(
    SalesPaymentsListResponsePaymentsItemStatusValue.voided,
  );
  factory SalesPaymentsListResponsePaymentsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesPaymentsListResponsePaymentsItemStatus");
    }
    for (final value in SalesPaymentsListResponsePaymentsItemStatusValue.values) {
      if (value.value == json) return SalesPaymentsListResponsePaymentsItemStatusKnown(value);
    }
    return SalesPaymentsListResponsePaymentsItemStatusUnknown(json);
  }
  String toJson();
}

final class SalesPaymentsListResponsePaymentsItemStatusKnown
    extends SalesPaymentsListResponsePaymentsItemStatus {
  const SalesPaymentsListResponsePaymentsItemStatusKnown(this.value);
  final SalesPaymentsListResponsePaymentsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentsListResponsePaymentsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesPaymentsListResponsePaymentsItemStatusKnown, value);
}

final class SalesPaymentsListResponsePaymentsItemStatusUnknown
    extends SalesPaymentsListResponsePaymentsItemStatus {
  const SalesPaymentsListResponsePaymentsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentsListResponsePaymentsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesPaymentsListResponsePaymentsItemStatusUnknown, rawValue);
}
