enum SalesPaymentCreateResponsePaymentStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const SalesPaymentCreateResponsePaymentStatusValue(this.value);
  final String value;
}

sealed class SalesPaymentCreateResponsePaymentStatus {
  const SalesPaymentCreateResponsePaymentStatus();
  static const confirmed = SalesPaymentCreateResponsePaymentStatusKnown(
    SalesPaymentCreateResponsePaymentStatusValue.confirmed,
  );
  static const voided = SalesPaymentCreateResponsePaymentStatusKnown(
    SalesPaymentCreateResponsePaymentStatusValue.voided,
  );
  factory SalesPaymentCreateResponsePaymentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesPaymentCreateResponsePaymentStatus");
    }
    for (final value in SalesPaymentCreateResponsePaymentStatusValue.values) {
      if (value.value == json) return SalesPaymentCreateResponsePaymentStatusKnown(value);
    }
    return SalesPaymentCreateResponsePaymentStatusUnknown(json);
  }
  String toJson();
}

final class SalesPaymentCreateResponsePaymentStatusKnown
    extends SalesPaymentCreateResponsePaymentStatus {
  const SalesPaymentCreateResponsePaymentStatusKnown(this.value);
  final SalesPaymentCreateResponsePaymentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentCreateResponsePaymentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesPaymentCreateResponsePaymentStatusKnown, value);
}

final class SalesPaymentCreateResponsePaymentStatusUnknown
    extends SalesPaymentCreateResponsePaymentStatus {
  const SalesPaymentCreateResponsePaymentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesPaymentCreateResponsePaymentStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesPaymentCreateResponsePaymentStatusUnknown, rawValue);
}
