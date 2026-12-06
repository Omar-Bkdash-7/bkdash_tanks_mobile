enum InvoicesListResponseInvoicesItemDeliveryMethodValue {
  pickup("PICKUP"),
  delivery("DELIVERY");

  const InvoicesListResponseInvoicesItemDeliveryMethodValue(this.value);
  final String value;
}

sealed class InvoicesListResponseInvoicesItemDeliveryMethod {
  const InvoicesListResponseInvoicesItemDeliveryMethod();
  static const pickup = InvoicesListResponseInvoicesItemDeliveryMethodKnown(
    InvoicesListResponseInvoicesItemDeliveryMethodValue.pickup,
  );
  static const delivery = InvoicesListResponseInvoicesItemDeliveryMethodKnown(
    InvoicesListResponseInvoicesItemDeliveryMethodValue.delivery,
  );
  factory InvoicesListResponseInvoicesItemDeliveryMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "InvoicesListResponseInvoicesItemDeliveryMethod");
    }
    for (final value in InvoicesListResponseInvoicesItemDeliveryMethodValue.values) {
      if (value.value == json) return InvoicesListResponseInvoicesItemDeliveryMethodKnown(value);
    }
    return InvoicesListResponseInvoicesItemDeliveryMethodUnknown(json);
  }
  String toJson();
}

final class InvoicesListResponseInvoicesItemDeliveryMethodKnown
    extends InvoicesListResponseInvoicesItemDeliveryMethod {
  const InvoicesListResponseInvoicesItemDeliveryMethodKnown(this.value);
  final InvoicesListResponseInvoicesItemDeliveryMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is InvoicesListResponseInvoicesItemDeliveryMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(InvoicesListResponseInvoicesItemDeliveryMethodKnown, value);
}

final class InvoicesListResponseInvoicesItemDeliveryMethodUnknown
    extends InvoicesListResponseInvoicesItemDeliveryMethod {
  const InvoicesListResponseInvoicesItemDeliveryMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is InvoicesListResponseInvoicesItemDeliveryMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(InvoicesListResponseInvoicesItemDeliveryMethodUnknown, rawValue);
}
