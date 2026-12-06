enum SalesReturnCreateResponseSalesReturnStatusValue {
  draft("DRAFT"),
  confirmed("CONFIRMED"),
  cancelled("CANCELLED");

  const SalesReturnCreateResponseSalesReturnStatusValue(this.value);
  final String value;
}

sealed class SalesReturnCreateResponseSalesReturnStatus {
  const SalesReturnCreateResponseSalesReturnStatus();
  static const draft = SalesReturnCreateResponseSalesReturnStatusKnown(
    SalesReturnCreateResponseSalesReturnStatusValue.draft,
  );
  static const confirmed = SalesReturnCreateResponseSalesReturnStatusKnown(
    SalesReturnCreateResponseSalesReturnStatusValue.confirmed,
  );
  static const cancelled = SalesReturnCreateResponseSalesReturnStatusKnown(
    SalesReturnCreateResponseSalesReturnStatusValue.cancelled,
  );
  factory SalesReturnCreateResponseSalesReturnStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesReturnCreateResponseSalesReturnStatus");
    }
    for (final value in SalesReturnCreateResponseSalesReturnStatusValue.values) {
      if (value.value == json) return SalesReturnCreateResponseSalesReturnStatusKnown(value);
    }
    return SalesReturnCreateResponseSalesReturnStatusUnknown(json);
  }
  String toJson();
}

final class SalesReturnCreateResponseSalesReturnStatusKnown
    extends SalesReturnCreateResponseSalesReturnStatus {
  const SalesReturnCreateResponseSalesReturnStatusKnown(this.value);
  final SalesReturnCreateResponseSalesReturnStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnCreateResponseSalesReturnStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesReturnCreateResponseSalesReturnStatusKnown, value);
}

final class SalesReturnCreateResponseSalesReturnStatusUnknown
    extends SalesReturnCreateResponseSalesReturnStatus {
  const SalesReturnCreateResponseSalesReturnStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnCreateResponseSalesReturnStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(SalesReturnCreateResponseSalesReturnStatusUnknown, rawValue);
}
