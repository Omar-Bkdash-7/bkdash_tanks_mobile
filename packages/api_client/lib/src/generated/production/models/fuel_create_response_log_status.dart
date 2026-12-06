enum FuelCreateResponseLogStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const FuelCreateResponseLogStatusValue(this.value);
  final String value;
}

sealed class FuelCreateResponseLogStatus {
  const FuelCreateResponseLogStatus();
  static const confirmed = FuelCreateResponseLogStatusKnown(
    FuelCreateResponseLogStatusValue.confirmed,
  );
  static const voided = FuelCreateResponseLogStatusKnown(FuelCreateResponseLogStatusValue.voided);
  factory FuelCreateResponseLogStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "FuelCreateResponseLogStatus");
    }
    for (final value in FuelCreateResponseLogStatusValue.values) {
      if (value.value == json) return FuelCreateResponseLogStatusKnown(value);
    }
    return FuelCreateResponseLogStatusUnknown(json);
  }
  String toJson();
}

final class FuelCreateResponseLogStatusKnown extends FuelCreateResponseLogStatus {
  const FuelCreateResponseLogStatusKnown(this.value);
  final FuelCreateResponseLogStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is FuelCreateResponseLogStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(FuelCreateResponseLogStatusKnown, value);
}

final class FuelCreateResponseLogStatusUnknown extends FuelCreateResponseLogStatus {
  const FuelCreateResponseLogStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is FuelCreateResponseLogStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(FuelCreateResponseLogStatusUnknown, rawValue);
}
