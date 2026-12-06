enum CashSaleCreateResponseInvoiceDeliveryStatusValue {
  notRequired("NOT_REQUIRED"),
  pending("PENDING"),
  delivered("DELIVERED");

  const CashSaleCreateResponseInvoiceDeliveryStatusValue(this.value);
  final String value;
}

sealed class CashSaleCreateResponseInvoiceDeliveryStatus {
  const CashSaleCreateResponseInvoiceDeliveryStatus();
  static const notRequired = CashSaleCreateResponseInvoiceDeliveryStatusKnown(
    CashSaleCreateResponseInvoiceDeliveryStatusValue.notRequired,
  );
  static const pending = CashSaleCreateResponseInvoiceDeliveryStatusKnown(
    CashSaleCreateResponseInvoiceDeliveryStatusValue.pending,
  );
  static const delivered = CashSaleCreateResponseInvoiceDeliveryStatusKnown(
    CashSaleCreateResponseInvoiceDeliveryStatusValue.delivered,
  );
  factory CashSaleCreateResponseInvoiceDeliveryStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CashSaleCreateResponseInvoiceDeliveryStatus");
    }
    for (final value in CashSaleCreateResponseInvoiceDeliveryStatusValue.values) {
      if (value.value == json) return CashSaleCreateResponseInvoiceDeliveryStatusKnown(value);
    }
    return CashSaleCreateResponseInvoiceDeliveryStatusUnknown(json);
  }
  String toJson();
}

final class CashSaleCreateResponseInvoiceDeliveryStatusKnown
    extends CashSaleCreateResponseInvoiceDeliveryStatus {
  const CashSaleCreateResponseInvoiceDeliveryStatusKnown(this.value);
  final CashSaleCreateResponseInvoiceDeliveryStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponseInvoiceDeliveryStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponseInvoiceDeliveryStatusKnown, value);
}

final class CashSaleCreateResponseInvoiceDeliveryStatusUnknown
    extends CashSaleCreateResponseInvoiceDeliveryStatus {
  const CashSaleCreateResponseInvoiceDeliveryStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponseInvoiceDeliveryStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponseInvoiceDeliveryStatusUnknown, rawValue);
}
