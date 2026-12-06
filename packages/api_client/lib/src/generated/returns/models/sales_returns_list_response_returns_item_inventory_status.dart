enum SalesReturnsListResponseReturnsItemInventoryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const SalesReturnsListResponseReturnsItemInventoryStatusValue(this.value);
  final String value;
}

sealed class SalesReturnsListResponseReturnsItemInventoryStatus {
  const SalesReturnsListResponseReturnsItemInventoryStatus();
  static const notRequired = SalesReturnsListResponseReturnsItemInventoryStatusKnown(
    SalesReturnsListResponseReturnsItemInventoryStatusValue.notRequired,
  );
  static const pending = SalesReturnsListResponseReturnsItemInventoryStatusKnown(
    SalesReturnsListResponseReturnsItemInventoryStatusValue.pending,
  );
  static const applied = SalesReturnsListResponseReturnsItemInventoryStatusKnown(
    SalesReturnsListResponseReturnsItemInventoryStatusValue.applied,
  );
  static const failed = SalesReturnsListResponseReturnsItemInventoryStatusKnown(
    SalesReturnsListResponseReturnsItemInventoryStatusValue.failed,
  );
  factory SalesReturnsListResponseReturnsItemInventoryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesReturnsListResponseReturnsItemInventoryStatus");
    }
    for (final value in SalesReturnsListResponseReturnsItemInventoryStatusValue.values) {
      if (value.value == json)
        return SalesReturnsListResponseReturnsItemInventoryStatusKnown(value);
    }
    return SalesReturnsListResponseReturnsItemInventoryStatusUnknown(json);
  }
  String toJson();
}

final class SalesReturnsListResponseReturnsItemInventoryStatusKnown
    extends SalesReturnsListResponseReturnsItemInventoryStatus {
  const SalesReturnsListResponseReturnsItemInventoryStatusKnown(this.value);
  final SalesReturnsListResponseReturnsItemInventoryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnsListResponseReturnsItemInventoryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesReturnsListResponseReturnsItemInventoryStatusKnown, value);
}

final class SalesReturnsListResponseReturnsItemInventoryStatusUnknown
    extends SalesReturnsListResponseReturnsItemInventoryStatus {
  const SalesReturnsListResponseReturnsItemInventoryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnsListResponseReturnsItemInventoryStatusUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(SalesReturnsListResponseReturnsItemInventoryStatusUnknown, rawValue);
}
