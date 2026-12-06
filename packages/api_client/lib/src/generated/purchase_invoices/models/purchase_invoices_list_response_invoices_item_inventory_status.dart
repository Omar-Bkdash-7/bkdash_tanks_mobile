enum PurchaseInvoicesListResponseInvoicesItemInventoryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  applied("APPLIED"),
  failed("FAILED");

  const PurchaseInvoicesListResponseInvoicesItemInventoryStatusValue(this.value);
  final String value;
}

sealed class PurchaseInvoicesListResponseInvoicesItemInventoryStatus {
  const PurchaseInvoicesListResponseInvoicesItemInventoryStatus();
  static const notRequired = PurchaseInvoicesListResponseInvoicesItemInventoryStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemInventoryStatusValue.notRequired,
  );
  static const pending = PurchaseInvoicesListResponseInvoicesItemInventoryStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemInventoryStatusValue.pending,
  );
  static const applied = PurchaseInvoicesListResponseInvoicesItemInventoryStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemInventoryStatusValue.applied,
  );
  static const failed = PurchaseInvoicesListResponseInvoicesItemInventoryStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemInventoryStatusValue.failed,
  );
  factory PurchaseInvoicesListResponseInvoicesItemInventoryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PurchaseInvoicesListResponseInvoicesItemInventoryStatus");
    }
    for (final value in PurchaseInvoicesListResponseInvoicesItemInventoryStatusValue.values) {
      if (value.value == json)
        return PurchaseInvoicesListResponseInvoicesItemInventoryStatusKnown(value);
    }
    return PurchaseInvoicesListResponseInvoicesItemInventoryStatusUnknown(json);
  }
  String toJson();
}

final class PurchaseInvoicesListResponseInvoicesItemInventoryStatusKnown
    extends PurchaseInvoicesListResponseInvoicesItemInventoryStatus {
  const PurchaseInvoicesListResponseInvoicesItemInventoryStatusKnown(this.value);
  final PurchaseInvoicesListResponseInvoicesItemInventoryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoicesListResponseInvoicesItemInventoryStatusKnown && other.value == value;
  @override
  int get hashCode =>
      Object.hash(PurchaseInvoicesListResponseInvoicesItemInventoryStatusKnown, value);
}

final class PurchaseInvoicesListResponseInvoicesItemInventoryStatusUnknown
    extends PurchaseInvoicesListResponseInvoicesItemInventoryStatus {
  const PurchaseInvoicesListResponseInvoicesItemInventoryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoicesListResponseInvoicesItemInventoryStatusUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(PurchaseInvoicesListResponseInvoicesItemInventoryStatusUnknown, rawValue);
}
