enum CashSaleCreateResponseInvoiceDeliveryMethodValue {
  pickup("PICKUP"),
  delivery("DELIVERY");

  const CashSaleCreateResponseInvoiceDeliveryMethodValue(this.value);
  final String value;
}

sealed class CashSaleCreateResponseInvoiceDeliveryMethod {
  const CashSaleCreateResponseInvoiceDeliveryMethod();
  static const pickup = CashSaleCreateResponseInvoiceDeliveryMethodKnown(
    CashSaleCreateResponseInvoiceDeliveryMethodValue.pickup,
  );
  static const delivery = CashSaleCreateResponseInvoiceDeliveryMethodKnown(
    CashSaleCreateResponseInvoiceDeliveryMethodValue.delivery,
  );
  factory CashSaleCreateResponseInvoiceDeliveryMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CashSaleCreateResponseInvoiceDeliveryMethod");
    }
    for (final value in CashSaleCreateResponseInvoiceDeliveryMethodValue.values) {
      if (value.value == json) return CashSaleCreateResponseInvoiceDeliveryMethodKnown(value);
    }
    return CashSaleCreateResponseInvoiceDeliveryMethodUnknown(json);
  }
  String toJson();
}

final class CashSaleCreateResponseInvoiceDeliveryMethodKnown
    extends CashSaleCreateResponseInvoiceDeliveryMethod {
  const CashSaleCreateResponseInvoiceDeliveryMethodKnown(this.value);
  final CashSaleCreateResponseInvoiceDeliveryMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponseInvoiceDeliveryMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponseInvoiceDeliveryMethodKnown, value);
}

final class CashSaleCreateResponseInvoiceDeliveryMethodUnknown
    extends CashSaleCreateResponseInvoiceDeliveryMethod {
  const CashSaleCreateResponseInvoiceDeliveryMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponseInvoiceDeliveryMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponseInvoiceDeliveryMethodUnknown, rawValue);
}
