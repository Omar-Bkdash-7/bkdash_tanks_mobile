enum InvoiceCreateResponseInvoiceDeliveryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  delivered("DELIVERED");

  const InvoiceCreateResponseInvoiceDeliveryStatusValue(this.value);
  final String value;
}

sealed class InvoiceCreateResponseInvoiceDeliveryStatus {
  const InvoiceCreateResponseInvoiceDeliveryStatus();
  static const notRequired = InvoiceCreateResponseInvoiceDeliveryStatusKnown(
    InvoiceCreateResponseInvoiceDeliveryStatusValue.notRequired,
  );
  static const pending = InvoiceCreateResponseInvoiceDeliveryStatusKnown(
    InvoiceCreateResponseInvoiceDeliveryStatusValue.pending,
  );
  static const delivered = InvoiceCreateResponseInvoiceDeliveryStatusKnown(
    InvoiceCreateResponseInvoiceDeliveryStatusValue.delivered,
  );
  factory InvoiceCreateResponseInvoiceDeliveryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "InvoiceCreateResponseInvoiceDeliveryStatus");
    }
    for (final value in InvoiceCreateResponseInvoiceDeliveryStatusValue.values) {
      if (value.value == json) return InvoiceCreateResponseInvoiceDeliveryStatusKnown(value);
    }
    return InvoiceCreateResponseInvoiceDeliveryStatusUnknown(json);
  }
  String toJson();
}

final class InvoiceCreateResponseInvoiceDeliveryStatusKnown
    extends InvoiceCreateResponseInvoiceDeliveryStatus {
  const InvoiceCreateResponseInvoiceDeliveryStatusKnown(this.value);
  final InvoiceCreateResponseInvoiceDeliveryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is InvoiceCreateResponseInvoiceDeliveryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(InvoiceCreateResponseInvoiceDeliveryStatusKnown, value);
}

final class InvoiceCreateResponseInvoiceDeliveryStatusUnknown
    extends InvoiceCreateResponseInvoiceDeliveryStatus {
  const InvoiceCreateResponseInvoiceDeliveryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is InvoiceCreateResponseInvoiceDeliveryStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(InvoiceCreateResponseInvoiceDeliveryStatusUnknown, rawValue);
}
