enum AdjustmentListResponseAdjustmentsItemStatusValue {
  draft("DRAFT"),
  confirmed("CONFIRMED"),
  cancelled("CANCELLED");

  const AdjustmentListResponseAdjustmentsItemStatusValue(this.value);
  final String value;
}

sealed class AdjustmentListResponseAdjustmentsItemStatus {
  const AdjustmentListResponseAdjustmentsItemStatus();
  static const draft = AdjustmentListResponseAdjustmentsItemStatusKnown(
    AdjustmentListResponseAdjustmentsItemStatusValue.draft,
  );
  static const confirmed = AdjustmentListResponseAdjustmentsItemStatusKnown(
    AdjustmentListResponseAdjustmentsItemStatusValue.confirmed,
  );
  static const cancelled = AdjustmentListResponseAdjustmentsItemStatusKnown(
    AdjustmentListResponseAdjustmentsItemStatusValue.cancelled,
  );
  factory AdjustmentListResponseAdjustmentsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "AdjustmentListResponseAdjustmentsItemStatus");
    }
    for (final value in AdjustmentListResponseAdjustmentsItemStatusValue.values) {
      if (value.value == json) return AdjustmentListResponseAdjustmentsItemStatusKnown(value);
    }
    return AdjustmentListResponseAdjustmentsItemStatusUnknown(json);
  }
  String toJson();
}

final class AdjustmentListResponseAdjustmentsItemStatusKnown
    extends AdjustmentListResponseAdjustmentsItemStatus {
  const AdjustmentListResponseAdjustmentsItemStatusKnown(this.value);
  final AdjustmentListResponseAdjustmentsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is AdjustmentListResponseAdjustmentsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(AdjustmentListResponseAdjustmentsItemStatusKnown, value);
}

final class AdjustmentListResponseAdjustmentsItemStatusUnknown
    extends AdjustmentListResponseAdjustmentsItemStatus {
  const AdjustmentListResponseAdjustmentsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is AdjustmentListResponseAdjustmentsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(AdjustmentListResponseAdjustmentsItemStatusUnknown, rawValue);
}
