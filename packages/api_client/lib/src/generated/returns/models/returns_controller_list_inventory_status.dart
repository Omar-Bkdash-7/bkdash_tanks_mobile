enum ReturnsControllerListInventoryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const ReturnsControllerListInventoryStatusValue(this.value);
  final String value;
}

sealed class ReturnsControllerListInventoryStatus {
  const ReturnsControllerListInventoryStatus();
  static const notRequired = ReturnsControllerListInventoryStatusKnown(
    ReturnsControllerListInventoryStatusValue.notRequired,
  );
  static const pending = ReturnsControllerListInventoryStatusKnown(
    ReturnsControllerListInventoryStatusValue.pending,
  );
  static const applied = ReturnsControllerListInventoryStatusKnown(
    ReturnsControllerListInventoryStatusValue.applied,
  );
  static const failed = ReturnsControllerListInventoryStatusKnown(
    ReturnsControllerListInventoryStatusValue.failed,
  );
  factory ReturnsControllerListInventoryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ReturnsControllerListInventoryStatus");
    }
    for (final value in ReturnsControllerListInventoryStatusValue.values) {
      if (value.value == json) return ReturnsControllerListInventoryStatusKnown(value);
    }
    return ReturnsControllerListInventoryStatusUnknown(json);
  }
  String toJson();
}

final class ReturnsControllerListInventoryStatusKnown extends ReturnsControllerListInventoryStatus {
  const ReturnsControllerListInventoryStatusKnown(this.value);
  final ReturnsControllerListInventoryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ReturnsControllerListInventoryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ReturnsControllerListInventoryStatusKnown, value);
}

final class ReturnsControllerListInventoryStatusUnknown
    extends ReturnsControllerListInventoryStatus {
  const ReturnsControllerListInventoryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ReturnsControllerListInventoryStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ReturnsControllerListInventoryStatusUnknown, rawValue);
}
