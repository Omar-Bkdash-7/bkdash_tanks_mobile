enum FuelCreateResponseLogInventoryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const FuelCreateResponseLogInventoryStatusValue(this.value);
  final String value;
}

sealed class FuelCreateResponseLogInventoryStatus {
  const FuelCreateResponseLogInventoryStatus();
  static const notRequired = FuelCreateResponseLogInventoryStatusKnown(
    FuelCreateResponseLogInventoryStatusValue.notRequired,
  );
  static const pending = FuelCreateResponseLogInventoryStatusKnown(
    FuelCreateResponseLogInventoryStatusValue.pending,
  );
  static const applied = FuelCreateResponseLogInventoryStatusKnown(
    FuelCreateResponseLogInventoryStatusValue.applied,
  );
  static const failed = FuelCreateResponseLogInventoryStatusKnown(
    FuelCreateResponseLogInventoryStatusValue.failed,
  );
  factory FuelCreateResponseLogInventoryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FuelCreateResponseLogInventoryStatus");
    }
    for (final value in FuelCreateResponseLogInventoryStatusValue.values) {
      if (value.value == json) return FuelCreateResponseLogInventoryStatusKnown(value);
    }
    return FuelCreateResponseLogInventoryStatusUnknown(json);
  }
  String toJson();
}

final class FuelCreateResponseLogInventoryStatusKnown extends FuelCreateResponseLogInventoryStatus {
  const FuelCreateResponseLogInventoryStatusKnown(this.value);
  final FuelCreateResponseLogInventoryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FuelCreateResponseLogInventoryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FuelCreateResponseLogInventoryStatusKnown, value);
}

final class FuelCreateResponseLogInventoryStatusUnknown
    extends FuelCreateResponseLogInventoryStatus {
  const FuelCreateResponseLogInventoryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FuelCreateResponseLogInventoryStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FuelCreateResponseLogInventoryStatusUnknown, rawValue);
}
