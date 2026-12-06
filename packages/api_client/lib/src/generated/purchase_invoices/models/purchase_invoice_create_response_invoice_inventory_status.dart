enum PurchaseInvoiceCreateResponseInvoiceInventoryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const PurchaseInvoiceCreateResponseInvoiceInventoryStatusValue(this.value);
  final String value;
}

sealed class PurchaseInvoiceCreateResponseInvoiceInventoryStatus {
  const PurchaseInvoiceCreateResponseInvoiceInventoryStatus();
  static const notRequired = PurchaseInvoiceCreateResponseInvoiceInventoryStatusKnown(
    PurchaseInvoiceCreateResponseInvoiceInventoryStatusValue.notRequired,
  );
  static const pending = PurchaseInvoiceCreateResponseInvoiceInventoryStatusKnown(
    PurchaseInvoiceCreateResponseInvoiceInventoryStatusValue.pending,
  );
  static const applied = PurchaseInvoiceCreateResponseInvoiceInventoryStatusKnown(
    PurchaseInvoiceCreateResponseInvoiceInventoryStatusValue.applied,
  );
  static const failed = PurchaseInvoiceCreateResponseInvoiceInventoryStatusKnown(
    PurchaseInvoiceCreateResponseInvoiceInventoryStatusValue.failed,
  );
  factory PurchaseInvoiceCreateResponseInvoiceInventoryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PurchaseInvoiceCreateResponseInvoiceInventoryStatus");
    }
    for (final value in PurchaseInvoiceCreateResponseInvoiceInventoryStatusValue.values) {
      if (value.value == json)
        return PurchaseInvoiceCreateResponseInvoiceInventoryStatusKnown(value);
    }
    return PurchaseInvoiceCreateResponseInvoiceInventoryStatusUnknown(json);
  }
  String toJson();
}

final class PurchaseInvoiceCreateResponseInvoiceInventoryStatusKnown
    extends PurchaseInvoiceCreateResponseInvoiceInventoryStatus {
  const PurchaseInvoiceCreateResponseInvoiceInventoryStatusKnown(this.value);
  final PurchaseInvoiceCreateResponseInvoiceInventoryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoiceCreateResponseInvoiceInventoryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PurchaseInvoiceCreateResponseInvoiceInventoryStatusKnown, value);
}

final class PurchaseInvoiceCreateResponseInvoiceInventoryStatusUnknown
    extends PurchaseInvoiceCreateResponseInvoiceInventoryStatus {
  const PurchaseInvoiceCreateResponseInvoiceInventoryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoiceCreateResponseInvoiceInventoryStatusUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(PurchaseInvoiceCreateResponseInvoiceInventoryStatusUnknown, rawValue);
}
