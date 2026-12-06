enum WageAdjustmentsListResponseAdjustmentsItemStatusValue {
  active("ACTIVE"),
  applied("APPLIED"),
  voided("VOIDED");

  const WageAdjustmentsListResponseAdjustmentsItemStatusValue(this.value);
  final String value;
}

sealed class WageAdjustmentsListResponseAdjustmentsItemStatus {
  const WageAdjustmentsListResponseAdjustmentsItemStatus();
  static const active = WageAdjustmentsListResponseAdjustmentsItemStatusKnown(
    WageAdjustmentsListResponseAdjustmentsItemStatusValue.active,
  );
  static const applied = WageAdjustmentsListResponseAdjustmentsItemStatusKnown(
    WageAdjustmentsListResponseAdjustmentsItemStatusValue.applied,
  );
  static const voided = WageAdjustmentsListResponseAdjustmentsItemStatusKnown(
    WageAdjustmentsListResponseAdjustmentsItemStatusValue.voided,
  );
  factory WageAdjustmentsListResponseAdjustmentsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "WageAdjustmentsListResponseAdjustmentsItemStatus");
    }
    for (final value in WageAdjustmentsListResponseAdjustmentsItemStatusValue.values) {
      if (value.value == json) return WageAdjustmentsListResponseAdjustmentsItemStatusKnown(value);
    }
    return WageAdjustmentsListResponseAdjustmentsItemStatusUnknown(json);
  }
  String toJson();
}

final class WageAdjustmentsListResponseAdjustmentsItemStatusKnown
    extends WageAdjustmentsListResponseAdjustmentsItemStatus {
  const WageAdjustmentsListResponseAdjustmentsItemStatusKnown(this.value);
  final WageAdjustmentsListResponseAdjustmentsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentsListResponseAdjustmentsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(WageAdjustmentsListResponseAdjustmentsItemStatusKnown, value);
}

final class WageAdjustmentsListResponseAdjustmentsItemStatusUnknown
    extends WageAdjustmentsListResponseAdjustmentsItemStatus {
  const WageAdjustmentsListResponseAdjustmentsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is WageAdjustmentsListResponseAdjustmentsItemStatusUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(WageAdjustmentsListResponseAdjustmentsItemStatusUnknown, rawValue);
}
