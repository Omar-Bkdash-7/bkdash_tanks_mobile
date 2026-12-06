enum FuelLogsListResponseLogsItemStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const FuelLogsListResponseLogsItemStatusValue(this.value);
  final String value;
}

sealed class FuelLogsListResponseLogsItemStatus {
  const FuelLogsListResponseLogsItemStatus();
  static const confirmed = FuelLogsListResponseLogsItemStatusKnown(
    FuelLogsListResponseLogsItemStatusValue.confirmed,
  );
  static const voided = FuelLogsListResponseLogsItemStatusKnown(
    FuelLogsListResponseLogsItemStatusValue.voided,
  );
  factory FuelLogsListResponseLogsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FuelLogsListResponseLogsItemStatus");
    }
    for (final value in FuelLogsListResponseLogsItemStatusValue.values) {
      if (value.value == json) return FuelLogsListResponseLogsItemStatusKnown(value);
    }
    return FuelLogsListResponseLogsItemStatusUnknown(json);
  }
  String toJson();
}

final class FuelLogsListResponseLogsItemStatusKnown extends FuelLogsListResponseLogsItemStatus {
  const FuelLogsListResponseLogsItemStatusKnown(this.value);
  final FuelLogsListResponseLogsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FuelLogsListResponseLogsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FuelLogsListResponseLogsItemStatusKnown, value);
}

final class FuelLogsListResponseLogsItemStatusUnknown extends FuelLogsListResponseLogsItemStatus {
  const FuelLogsListResponseLogsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FuelLogsListResponseLogsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FuelLogsListResponseLogsItemStatusUnknown, rawValue);
}
