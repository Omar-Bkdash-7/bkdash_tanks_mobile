enum WageAdjustmentCreateResponseAdjustmentStatusValue {
  active("ACTIVE"),
  applied("APPLIED"),
  voided("VOIDED");

  const WageAdjustmentCreateResponseAdjustmentStatusValue(this.value);
  final String value;
}

sealed class WageAdjustmentCreateResponseAdjustmentStatus {
  const WageAdjustmentCreateResponseAdjustmentStatus();
  static const active = WageAdjustmentCreateResponseAdjustmentStatusKnown(
    WageAdjustmentCreateResponseAdjustmentStatusValue.active,
  );
  static const applied = WageAdjustmentCreateResponseAdjustmentStatusKnown(
    WageAdjustmentCreateResponseAdjustmentStatusValue.applied,
  );
  static const voided = WageAdjustmentCreateResponseAdjustmentStatusKnown(
    WageAdjustmentCreateResponseAdjustmentStatusValue.voided,
  );
  factory WageAdjustmentCreateResponseAdjustmentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WageAdjustmentCreateResponseAdjustmentStatus");
    }
    for (final value in WageAdjustmentCreateResponseAdjustmentStatusValue.values) {
      if (value.value == json) return WageAdjustmentCreateResponseAdjustmentStatusKnown(value);
    }
    return WageAdjustmentCreateResponseAdjustmentStatusUnknown(json);
  }
  String toJson();
}

final class WageAdjustmentCreateResponseAdjustmentStatusKnown
    extends WageAdjustmentCreateResponseAdjustmentStatus {
  const WageAdjustmentCreateResponseAdjustmentStatusKnown(this.value);
  final WageAdjustmentCreateResponseAdjustmentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateResponseAdjustmentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateResponseAdjustmentStatusKnown, value);
}

final class WageAdjustmentCreateResponseAdjustmentStatusUnknown
    extends WageAdjustmentCreateResponseAdjustmentStatus {
  const WageAdjustmentCreateResponseAdjustmentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentCreateResponseAdjustmentStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(WageAdjustmentCreateResponseAdjustmentStatusUnknown, rawValue);
}
