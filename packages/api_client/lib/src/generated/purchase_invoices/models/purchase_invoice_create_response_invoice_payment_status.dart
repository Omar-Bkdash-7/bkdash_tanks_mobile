enum PurchaseInvoiceCreateResponseInvoicePaymentStatusValue {
  unpaid("UNPAID"),
  partial("PARTIAL"),
  paid("PAID");

  const PurchaseInvoiceCreateResponseInvoicePaymentStatusValue(this.value);
  final String value;
}

sealed class PurchaseInvoiceCreateResponseInvoicePaymentStatus {
  const PurchaseInvoiceCreateResponseInvoicePaymentStatus();
  static const unpaid = PurchaseInvoiceCreateResponseInvoicePaymentStatusKnown(
    PurchaseInvoiceCreateResponseInvoicePaymentStatusValue.unpaid,
  );
  static const partial = PurchaseInvoiceCreateResponseInvoicePaymentStatusKnown(
    PurchaseInvoiceCreateResponseInvoicePaymentStatusValue.partial,
  );
  static const paid = PurchaseInvoiceCreateResponseInvoicePaymentStatusKnown(
    PurchaseInvoiceCreateResponseInvoicePaymentStatusValue.paid,
  );
  factory PurchaseInvoiceCreateResponseInvoicePaymentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "PurchaseInvoiceCreateResponseInvoicePaymentStatus");
    }
    for (final value in PurchaseInvoiceCreateResponseInvoicePaymentStatusValue.values) {
      if (value.value == json) return PurchaseInvoiceCreateResponseInvoicePaymentStatusKnown(value);
    }
    return PurchaseInvoiceCreateResponseInvoicePaymentStatusUnknown(json);
  }
  String toJson();
}

final class PurchaseInvoiceCreateResponseInvoicePaymentStatusKnown
    extends PurchaseInvoiceCreateResponseInvoicePaymentStatus {
  const PurchaseInvoiceCreateResponseInvoicePaymentStatusKnown(this.value);
  final PurchaseInvoiceCreateResponseInvoicePaymentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoiceCreateResponseInvoicePaymentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(PurchaseInvoiceCreateResponseInvoicePaymentStatusKnown, value);
}

final class PurchaseInvoiceCreateResponseInvoicePaymentStatusUnknown
    extends PurchaseInvoiceCreateResponseInvoicePaymentStatus {
  const PurchaseInvoiceCreateResponseInvoicePaymentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoiceCreateResponseInvoicePaymentStatusUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(PurchaseInvoiceCreateResponseInvoicePaymentStatusUnknown, rawValue);
}
