enum InvoiceCreateResponseInvoicePaymentStatusValue {
  unpaid("UNPAID"),
  partial("PARTIAL"),
  paid("PAID");

  const InvoiceCreateResponseInvoicePaymentStatusValue(this.value);
  final String value;
}

sealed class InvoiceCreateResponseInvoicePaymentStatus {
  const InvoiceCreateResponseInvoicePaymentStatus();
  static const unpaid = InvoiceCreateResponseInvoicePaymentStatusKnown(
    InvoiceCreateResponseInvoicePaymentStatusValue.unpaid,
  );
  static const partial = InvoiceCreateResponseInvoicePaymentStatusKnown(
    InvoiceCreateResponseInvoicePaymentStatusValue.partial,
  );
  static const paid = InvoiceCreateResponseInvoicePaymentStatusKnown(
    InvoiceCreateResponseInvoicePaymentStatusValue.paid,
  );
  factory InvoiceCreateResponseInvoicePaymentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "InvoiceCreateResponseInvoicePaymentStatus");
    }
    for (final value in InvoiceCreateResponseInvoicePaymentStatusValue.values) {
      if (value.value == json) return InvoiceCreateResponseInvoicePaymentStatusKnown(value);
    }
    return InvoiceCreateResponseInvoicePaymentStatusUnknown(json);
  }
  String toJson();
}

final class InvoiceCreateResponseInvoicePaymentStatusKnown
    extends InvoiceCreateResponseInvoicePaymentStatus {
  const InvoiceCreateResponseInvoicePaymentStatusKnown(this.value);
  final InvoiceCreateResponseInvoicePaymentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is InvoiceCreateResponseInvoicePaymentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(InvoiceCreateResponseInvoicePaymentStatusKnown, value);
}

final class InvoiceCreateResponseInvoicePaymentStatusUnknown
    extends InvoiceCreateResponseInvoicePaymentStatus {
  const InvoiceCreateResponseInvoicePaymentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is InvoiceCreateResponseInvoicePaymentStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(InvoiceCreateResponseInvoicePaymentStatusUnknown, rawValue);
}
