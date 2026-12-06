enum PurchaseInvoicesListResponseInvoicesItemPaymentStatusValue {
  unpaid("UNPAID"),
  partial("PARTIAL"),
  paid("PAID");

  const PurchaseInvoicesListResponseInvoicesItemPaymentStatusValue(this.value);
  final String value;
}

sealed class PurchaseInvoicesListResponseInvoicesItemPaymentStatus {
  const PurchaseInvoicesListResponseInvoicesItemPaymentStatus();
  static const unpaid = PurchaseInvoicesListResponseInvoicesItemPaymentStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemPaymentStatusValue.unpaid,
  );
  static const partial = PurchaseInvoicesListResponseInvoicesItemPaymentStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemPaymentStatusValue.partial,
  );
  static const paid = PurchaseInvoicesListResponseInvoicesItemPaymentStatusKnown(
    PurchaseInvoicesListResponseInvoicesItemPaymentStatusValue.paid,
  );
  factory PurchaseInvoicesListResponseInvoicesItemPaymentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PurchaseInvoicesListResponseInvoicesItemPaymentStatus");
    }
    for (final value in PurchaseInvoicesListResponseInvoicesItemPaymentStatusValue.values) {
      if (value.value == json)
        return PurchaseInvoicesListResponseInvoicesItemPaymentStatusKnown(value);
    }
    return PurchaseInvoicesListResponseInvoicesItemPaymentStatusUnknown(json);
  }
  String toJson();
}

final class PurchaseInvoicesListResponseInvoicesItemPaymentStatusKnown
    extends PurchaseInvoicesListResponseInvoicesItemPaymentStatus {
  const PurchaseInvoicesListResponseInvoicesItemPaymentStatusKnown(this.value);
  final PurchaseInvoicesListResponseInvoicesItemPaymentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoicesListResponseInvoicesItemPaymentStatusKnown && other.value == value;
  @override
  int get hashCode =>
      Object.hash(PurchaseInvoicesListResponseInvoicesItemPaymentStatusKnown, value);
}

final class PurchaseInvoicesListResponseInvoicesItemPaymentStatusUnknown
    extends PurchaseInvoicesListResponseInvoicesItemPaymentStatus {
  const PurchaseInvoicesListResponseInvoicesItemPaymentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoicesListResponseInvoicesItemPaymentStatusUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(PurchaseInvoicesListResponseInvoicesItemPaymentStatusUnknown, rawValue);
}
