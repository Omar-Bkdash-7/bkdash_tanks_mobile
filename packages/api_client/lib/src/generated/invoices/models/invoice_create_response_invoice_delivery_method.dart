enum InvoiceCreateResponseInvoiceDeliveryMethodValue {
  pickup("PICKUP"),
  delivery("DELIVERY");

  const InvoiceCreateResponseInvoiceDeliveryMethodValue(this.value);
  final String value;
}

sealed class InvoiceCreateResponseInvoiceDeliveryMethod {
  const InvoiceCreateResponseInvoiceDeliveryMethod();
  static const pickup = InvoiceCreateResponseInvoiceDeliveryMethodKnown(
    InvoiceCreateResponseInvoiceDeliveryMethodValue.pickup,
  );
  static const delivery = InvoiceCreateResponseInvoiceDeliveryMethodKnown(
    InvoiceCreateResponseInvoiceDeliveryMethodValue.delivery,
  );
  factory InvoiceCreateResponseInvoiceDeliveryMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "InvoiceCreateResponseInvoiceDeliveryMethod");
    }
    for (final value in InvoiceCreateResponseInvoiceDeliveryMethodValue.values) {
      if (value.value == json) return InvoiceCreateResponseInvoiceDeliveryMethodKnown(value);
    }
    return InvoiceCreateResponseInvoiceDeliveryMethodUnknown(json);
  }
  String toJson();
}

final class InvoiceCreateResponseInvoiceDeliveryMethodKnown
    extends InvoiceCreateResponseInvoiceDeliveryMethod {
  const InvoiceCreateResponseInvoiceDeliveryMethodKnown(this.value);
  final InvoiceCreateResponseInvoiceDeliveryMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is InvoiceCreateResponseInvoiceDeliveryMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(InvoiceCreateResponseInvoiceDeliveryMethodKnown, value);
}

final class InvoiceCreateResponseInvoiceDeliveryMethodUnknown
    extends InvoiceCreateResponseInvoiceDeliveryMethod {
  const InvoiceCreateResponseInvoiceDeliveryMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is InvoiceCreateResponseInvoiceDeliveryMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(InvoiceCreateResponseInvoiceDeliveryMethodUnknown, rawValue);
}
