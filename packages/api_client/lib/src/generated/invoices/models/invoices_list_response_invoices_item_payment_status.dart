enum InvoicesListResponseInvoicesItemPaymentStatusValue {
  unpaid("UNPAID"),
  partial("PARTIAL"),
  paid("PAID");

  const InvoicesListResponseInvoicesItemPaymentStatusValue(this.value);
  final String value;
}

sealed class InvoicesListResponseInvoicesItemPaymentStatus {
  const InvoicesListResponseInvoicesItemPaymentStatus();
  static const unpaid = InvoicesListResponseInvoicesItemPaymentStatusKnown(
    InvoicesListResponseInvoicesItemPaymentStatusValue.unpaid,
  );
  static const partial = InvoicesListResponseInvoicesItemPaymentStatusKnown(
    InvoicesListResponseInvoicesItemPaymentStatusValue.partial,
  );
  static const paid = InvoicesListResponseInvoicesItemPaymentStatusKnown(
    InvoicesListResponseInvoicesItemPaymentStatusValue.paid,
  );
  factory InvoicesListResponseInvoicesItemPaymentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "InvoicesListResponseInvoicesItemPaymentStatus");
    }
    for (final value in InvoicesListResponseInvoicesItemPaymentStatusValue.values) {
      if (value.value == json) return InvoicesListResponseInvoicesItemPaymentStatusKnown(value);
    }
    return InvoicesListResponseInvoicesItemPaymentStatusUnknown(json);
  }
  String toJson();
}

final class InvoicesListResponseInvoicesItemPaymentStatusKnown
    extends InvoicesListResponseInvoicesItemPaymentStatus {
  const InvoicesListResponseInvoicesItemPaymentStatusKnown(this.value);
  final InvoicesListResponseInvoicesItemPaymentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is InvoicesListResponseInvoicesItemPaymentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(InvoicesListResponseInvoicesItemPaymentStatusKnown, value);
}

final class InvoicesListResponseInvoicesItemPaymentStatusUnknown
    extends InvoicesListResponseInvoicesItemPaymentStatus {
  const InvoicesListResponseInvoicesItemPaymentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is InvoicesListResponseInvoicesItemPaymentStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(InvoicesListResponseInvoicesItemPaymentStatusUnknown, rawValue);
}
