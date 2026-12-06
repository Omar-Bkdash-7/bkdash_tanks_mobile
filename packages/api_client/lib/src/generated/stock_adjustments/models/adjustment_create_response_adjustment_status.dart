enum AdjustmentCreateResponseAdjustmentStatusValue {
  draft("DRAFT"),
  confirmed("CONFIRMED"),
  cancelled("CANCELLED");

  const AdjustmentCreateResponseAdjustmentStatusValue(this.value);
  final String value;
}

sealed class AdjustmentCreateResponseAdjustmentStatus {
  const AdjustmentCreateResponseAdjustmentStatus();
  static const draft = AdjustmentCreateResponseAdjustmentStatusKnown(
    AdjustmentCreateResponseAdjustmentStatusValue.draft,
  );
  static const confirmed = AdjustmentCreateResponseAdjustmentStatusKnown(
    AdjustmentCreateResponseAdjustmentStatusValue.confirmed,
  );
  static const cancelled = AdjustmentCreateResponseAdjustmentStatusKnown(
    AdjustmentCreateResponseAdjustmentStatusValue.cancelled,
  );
  factory AdjustmentCreateResponseAdjustmentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AdjustmentCreateResponseAdjustmentStatus");
    }
    for (final value in AdjustmentCreateResponseAdjustmentStatusValue.values) {
      if (value.value == json) return AdjustmentCreateResponseAdjustmentStatusKnown(value);
    }
    return AdjustmentCreateResponseAdjustmentStatusUnknown(json);
  }
  String toJson();
}

final class AdjustmentCreateResponseAdjustmentStatusKnown
    extends AdjustmentCreateResponseAdjustmentStatus {
  const AdjustmentCreateResponseAdjustmentStatusKnown(this.value);
  final AdjustmentCreateResponseAdjustmentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AdjustmentCreateResponseAdjustmentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AdjustmentCreateResponseAdjustmentStatusKnown, value);
}

final class AdjustmentCreateResponseAdjustmentStatusUnknown
    extends AdjustmentCreateResponseAdjustmentStatus {
  const AdjustmentCreateResponseAdjustmentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AdjustmentCreateResponseAdjustmentStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AdjustmentCreateResponseAdjustmentStatusUnknown, rawValue);
}
