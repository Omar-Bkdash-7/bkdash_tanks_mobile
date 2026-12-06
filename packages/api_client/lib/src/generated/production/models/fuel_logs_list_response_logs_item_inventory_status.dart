enum FuelLogsListResponseLogsItemInventoryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const FuelLogsListResponseLogsItemInventoryStatusValue(this.value);
  final String value;
}

sealed class FuelLogsListResponseLogsItemInventoryStatus {
  const FuelLogsListResponseLogsItemInventoryStatus();
  static const notRequired = FuelLogsListResponseLogsItemInventoryStatusKnown(
    FuelLogsListResponseLogsItemInventoryStatusValue.notRequired,
  );
  static const pending = FuelLogsListResponseLogsItemInventoryStatusKnown(
    FuelLogsListResponseLogsItemInventoryStatusValue.pending,
  );
  static const applied = FuelLogsListResponseLogsItemInventoryStatusKnown(
    FuelLogsListResponseLogsItemInventoryStatusValue.applied,
  );
  static const failed = FuelLogsListResponseLogsItemInventoryStatusKnown(
    FuelLogsListResponseLogsItemInventoryStatusValue.failed,
  );
  factory FuelLogsListResponseLogsItemInventoryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FuelLogsListResponseLogsItemInventoryStatus");
    }
    for (final value in FuelLogsListResponseLogsItemInventoryStatusValue.values) {
      if (value.value == json) return FuelLogsListResponseLogsItemInventoryStatusKnown(value);
    }
    return FuelLogsListResponseLogsItemInventoryStatusUnknown(json);
  }
  String toJson();
}

final class FuelLogsListResponseLogsItemInventoryStatusKnown
    extends FuelLogsListResponseLogsItemInventoryStatus {
  const FuelLogsListResponseLogsItemInventoryStatusKnown(this.value);
  final FuelLogsListResponseLogsItemInventoryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FuelLogsListResponseLogsItemInventoryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FuelLogsListResponseLogsItemInventoryStatusKnown, value);
}

final class FuelLogsListResponseLogsItemInventoryStatusUnknown
    extends FuelLogsListResponseLogsItemInventoryStatus {
  const FuelLogsListResponseLogsItemInventoryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FuelLogsListResponseLogsItemInventoryStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FuelLogsListResponseLogsItemInventoryStatusUnknown, rawValue);
}
