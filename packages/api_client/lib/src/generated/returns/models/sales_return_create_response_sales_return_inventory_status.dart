enum SalesReturnCreateResponseSalesReturnInventoryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const SalesReturnCreateResponseSalesReturnInventoryStatusValue(this.value);
  final String value;
}

sealed class SalesReturnCreateResponseSalesReturnInventoryStatus {
  const SalesReturnCreateResponseSalesReturnInventoryStatus();
  static const notRequired = SalesReturnCreateResponseSalesReturnInventoryStatusKnown(
    SalesReturnCreateResponseSalesReturnInventoryStatusValue.notRequired,
  );
  static const pending = SalesReturnCreateResponseSalesReturnInventoryStatusKnown(
    SalesReturnCreateResponseSalesReturnInventoryStatusValue.pending,
  );
  static const applied = SalesReturnCreateResponseSalesReturnInventoryStatusKnown(
    SalesReturnCreateResponseSalesReturnInventoryStatusValue.applied,
  );
  static const failed = SalesReturnCreateResponseSalesReturnInventoryStatusKnown(
    SalesReturnCreateResponseSalesReturnInventoryStatusValue.failed,
  );
  factory SalesReturnCreateResponseSalesReturnInventoryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "SalesReturnCreateResponseSalesReturnInventoryStatus");
    }
    for (final value in SalesReturnCreateResponseSalesReturnInventoryStatusValue.values) {
      if (value.value == json)
        return SalesReturnCreateResponseSalesReturnInventoryStatusKnown(value);
    }
    return SalesReturnCreateResponseSalesReturnInventoryStatusUnknown(json);
  }
  String toJson();
}

final class SalesReturnCreateResponseSalesReturnInventoryStatusKnown
    extends SalesReturnCreateResponseSalesReturnInventoryStatus {
  const SalesReturnCreateResponseSalesReturnInventoryStatusKnown(this.value);
  final SalesReturnCreateResponseSalesReturnInventoryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnCreateResponseSalesReturnInventoryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(SalesReturnCreateResponseSalesReturnInventoryStatusKnown, value);
}

final class SalesReturnCreateResponseSalesReturnInventoryStatusUnknown
    extends SalesReturnCreateResponseSalesReturnInventoryStatus {
  const SalesReturnCreateResponseSalesReturnInventoryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is SalesReturnCreateResponseSalesReturnInventoryStatusUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(SalesReturnCreateResponseSalesReturnInventoryStatusUnknown, rawValue);
}
