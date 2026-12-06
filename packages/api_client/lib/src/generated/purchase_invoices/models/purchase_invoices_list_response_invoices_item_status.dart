enum PurchaseInvoicesListResponseInvoicesItemStatusValue {
  draft("DRAFT"),
  confirmed("CONFIRMED"),
  cancelled("CANCELLED");

  const PurchaseInvoicesListResponseInvoicesItemStatusValue(this.value);
  final String value;
}

sealed class PurchaseInvoicesListResponseInvoicesItemStatus {
  const PurchaseInvoicesListResponseInvoicesItemStatus();
  static const draft = PurchaseInvoicesListResponseInvoicesItemStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemStatusValue.draft,
  );
  static const confirmed = PurchaseInvoicesListResponseInvoicesItemStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemStatusValue.confirmed,
  );
  static const cancelled = PurchaseInvoicesListResponseInvoicesItemStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemStatusValue.cancelled,
  );
  factory PurchaseInvoicesListResponseInvoicesItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PurchaseInvoicesListResponseInvoicesItemStatus");
    }
    for (final value in PurchaseInvoicesListResponseInvoicesItemStatusValue.values) {
      if (value.value == json) return PurchaseInvoicesListResponseInvoicesItemStatusKnown(value);
    }
    return PurchaseInvoicesListResponseInvoicesItemStatusUnknown(json);
  }
  String toJson();
}

final class PurchaseInvoicesListResponseInvoicesItemStatusKnown
    extends PurchaseInvoicesListResponseInvoicesItemStatus {
  const PurchaseInvoicesListResponseInvoicesItemStatusKnown(this.value);
  final PurchaseInvoicesListResponseInvoicesItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoicesListResponseInvoicesItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PurchaseInvoicesListResponseInvoicesItemStatusKnown, value);
}

final class PurchaseInvoicesListResponseInvoicesItemStatusUnknown
    extends PurchaseInvoicesListResponseInvoicesItemStatus {
  const PurchaseInvoicesListResponseInvoicesItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoicesListResponseInvoicesItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PurchaseInvoicesListResponseInvoicesItemStatusUnknown, rawValue);
}
