enum PurchaseInvoiceCreateResponseInvoiceStatusValue {
  draft("DRAFT"),
  confirmed("CONFIRMED"),
  cancelled("CANCELLED");

  const PurchaseInvoiceCreateResponseInvoiceStatusValue(this.value);
  final String value;
}

sealed class PurchaseInvoiceCreateResponseInvoiceStatus {
  const PurchaseInvoiceCreateResponseInvoiceStatus();
  static const draft = PurchaseInvoiceCreateResponseInvoiceStatusKnown(
    PurchaseInvoiceCreateResponseInvoiceStatusValue.draft,
  );
  static const confirmed = PurchaseInvoiceCreateResponseInvoiceStatusKnown(
    PurchaseInvoiceCreateResponseInvoiceStatusValue.confirmed,
  );
  static const cancelled = PurchaseInvoiceCreateResponseInvoiceStatusKnown(
    PurchaseInvoiceCreateResponseInvoiceStatusValue.cancelled,
  );
  factory PurchaseInvoiceCreateResponseInvoiceStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PurchaseInvoiceCreateResponseInvoiceStatus");
    }
    for (final value in PurchaseInvoiceCreateResponseInvoiceStatusValue.values) {
      if (value.value == json) return PurchaseInvoiceCreateResponseInvoiceStatusKnown(value);
    }
    return PurchaseInvoiceCreateResponseInvoiceStatusUnknown(json);
  }
  String toJson();
}

final class PurchaseInvoiceCreateResponseInvoiceStatusKnown
    extends PurchaseInvoiceCreateResponseInvoiceStatus {
  const PurchaseInvoiceCreateResponseInvoiceStatusKnown(this.value);
  final PurchaseInvoiceCreateResponseInvoiceStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoiceCreateResponseInvoiceStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PurchaseInvoiceCreateResponseInvoiceStatusKnown, value);
}

final class PurchaseInvoiceCreateResponseInvoiceStatusUnknown
    extends PurchaseInvoiceCreateResponseInvoiceStatus {
  const PurchaseInvoiceCreateResponseInvoiceStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoiceCreateResponseInvoiceStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(PurchaseInvoiceCreateResponseInvoiceStatusUnknown, rawValue);
}
