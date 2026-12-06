enum InvoicesListResponseInvoicesItemDeliveryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  delivered("DELIVERED");

  const InvoicesListResponseInvoicesItemDeliveryStatusValue(this.value);
  final String value;
}

sealed class InvoicesListResponseInvoicesItemDeliveryStatus {
  const InvoicesListResponseInvoicesItemDeliveryStatus();
  static const notRequired = InvoicesListResponseInvoicesItemDeliveryStatusKnown(
    InvoicesListResponseInvoicesItemDeliveryStatusValue.notRequired,
  );
  static const pending = InvoicesListResponseInvoicesItemDeliveryStatusKnown(
    InvoicesListResponseInvoicesItemDeliveryStatusValue.pending,
  );
  static const delivered = InvoicesListResponseInvoicesItemDeliveryStatusKnown(
    InvoicesListResponseInvoicesItemDeliveryStatusValue.delivered,
  );
  factory InvoicesListResponseInvoicesItemDeliveryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "InvoicesListResponseInvoicesItemDeliveryStatus");
    }
    for (final value in InvoicesListResponseInvoicesItemDeliveryStatusValue.values) {
      if (value.value == json) return InvoicesListResponseInvoicesItemDeliveryStatusKnown(value);
    }
    return InvoicesListResponseInvoicesItemDeliveryStatusUnknown(json);
  }
  String toJson();
}

final class InvoicesListResponseInvoicesItemDeliveryStatusKnown
    extends InvoicesListResponseInvoicesItemDeliveryStatus {
  const InvoicesListResponseInvoicesItemDeliveryStatusKnown(this.value);
  final InvoicesListResponseInvoicesItemDeliveryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is InvoicesListResponseInvoicesItemDeliveryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(InvoicesListResponseInvoicesItemDeliveryStatusKnown, value);
}

final class InvoicesListResponseInvoicesItemDeliveryStatusUnknown
    extends InvoicesListResponseInvoicesItemDeliveryStatus {
  const InvoicesListResponseInvoicesItemDeliveryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is InvoicesListResponseInvoicesItemDeliveryStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(InvoicesListResponseInvoicesItemDeliveryStatusUnknown, rawValue);
}
