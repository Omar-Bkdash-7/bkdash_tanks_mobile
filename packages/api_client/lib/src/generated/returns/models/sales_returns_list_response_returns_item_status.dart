enum SalesReturnsListResponseReturnsItemStatusValue {
  draft("DRAFT"),
  confirmed("CONFIRMED"),
  cancelled("CANCELLED");

  const SalesReturnsListResponseReturnsItemStatusValue(this.value);
  final String value;
}

sealed class SalesReturnsListResponseReturnsItemStatus {
  const SalesReturnsListResponseReturnsItemStatus();
  static const draft = SalesReturnsListResponseReturnsItemStatusKnown(
    SalesReturnsListResponseReturnsItemStatusValue.draft,
  );
  static const confirmed = SalesReturnsListResponseReturnsItemStatusKnown(
    SalesReturnsListResponseReturnsItemStatusValue.confirmed,
  );
  static const cancelled = SalesReturnsListResponseReturnsItemStatusKnown(
    SalesReturnsListResponseReturnsItemStatusValue.cancelled,
  );
  factory SalesReturnsListResponseReturnsItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesReturnsListResponseReturnsItemStatus");
    }
    for (final value in SalesReturnsListResponseReturnsItemStatusValue.values) {
      if (value.value == json) return SalesReturnsListResponseReturnsItemStatusKnown(value);
    }
    return SalesReturnsListResponseReturnsItemStatusUnknown(json);
  }
  String toJson();
}

final class SalesReturnsListResponseReturnsItemStatusKnown
    extends SalesReturnsListResponseReturnsItemStatus {
  const SalesReturnsListResponseReturnsItemStatusKnown(this.value);
  final SalesReturnsListResponseReturnsItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnsListResponseReturnsItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesReturnsListResponseReturnsItemStatusKnown, value);
}

final class SalesReturnsListResponseReturnsItemStatusUnknown
    extends SalesReturnsListResponseReturnsItemStatus {
  const SalesReturnsListResponseReturnsItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnsListResponseReturnsItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesReturnsListResponseReturnsItemStatusUnknown, rawValue);
}
