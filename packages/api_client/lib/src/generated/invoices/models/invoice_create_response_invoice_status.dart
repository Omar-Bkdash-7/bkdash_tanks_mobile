enum InvoiceCreateResponseInvoiceStatusValue {
  draft("DRAFT"),
  confirming("CONFIRMING"),
  confirmed("CONFIRMED"),
  rejected("REJECTED"),
  cancelled("CANCELLED");

  const InvoiceCreateResponseInvoiceStatusValue(this.value);
  final String value;
}

sealed class InvoiceCreateResponseInvoiceStatus {
  const InvoiceCreateResponseInvoiceStatus();
  static const draft = InvoiceCreateResponseInvoiceStatusKnown(
    InvoiceCreateResponseInvoiceStatusValue.draft,
  );
  static const confirming = InvoiceCreateResponseInvoiceStatusKnown(
    InvoiceCreateResponseInvoiceStatusValue.confirming,
  );
  static const confirmed = InvoiceCreateResponseInvoiceStatusKnown(
    InvoiceCreateResponseInvoiceStatusValue.confirmed,
  );
  static const rejected = InvoiceCreateResponseInvoiceStatusKnown(
    InvoiceCreateResponseInvoiceStatusValue.rejected,
  );
  static const cancelled = InvoiceCreateResponseInvoiceStatusKnown(
    InvoiceCreateResponseInvoiceStatusValue.cancelled,
  );
  factory InvoiceCreateResponseInvoiceStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "InvoiceCreateResponseInvoiceStatus");
    }
    for (final value in InvoiceCreateResponseInvoiceStatusValue.values) {
      if (value.value == json) return InvoiceCreateResponseInvoiceStatusKnown(value);
    }
    return InvoiceCreateResponseInvoiceStatusUnknown(json);
  }
  String toJson();
}

final class InvoiceCreateResponseInvoiceStatusKnown extends InvoiceCreateResponseInvoiceStatus {
  const InvoiceCreateResponseInvoiceStatusKnown(this.value);
  final InvoiceCreateResponseInvoiceStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is InvoiceCreateResponseInvoiceStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(InvoiceCreateResponseInvoiceStatusKnown, value);
}

final class InvoiceCreateResponseInvoiceStatusUnknown extends InvoiceCreateResponseInvoiceStatus {
  const InvoiceCreateResponseInvoiceStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is InvoiceCreateResponseInvoiceStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(InvoiceCreateResponseInvoiceStatusUnknown, rawValue);
}
