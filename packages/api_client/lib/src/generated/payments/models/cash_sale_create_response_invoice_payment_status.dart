enum CashSaleCreateResponseInvoicePaymentStatusValue {
  unpaid("UNPAID"),
  partial("PARTIAL"),
  paid("PAID");

  const CashSaleCreateResponseInvoicePaymentStatusValue(this.value);
  final String value;
}

sealed class CashSaleCreateResponseInvoicePaymentStatus {
  const CashSaleCreateResponseInvoicePaymentStatus();
  static const unpaid = CashSaleCreateResponseInvoicePaymentStatusKnown(
    CashSaleCreateResponseInvoicePaymentStatusValue.unpaid,
  );
  static const partial = CashSaleCreateResponseInvoicePaymentStatusKnown(
    CashSaleCreateResponseInvoicePaymentStatusValue.partial,
  );
  static const paid = CashSaleCreateResponseInvoicePaymentStatusKnown(
    CashSaleCreateResponseInvoicePaymentStatusValue.paid,
  );
  factory CashSaleCreateResponseInvoicePaymentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CashSaleCreateResponseInvoicePaymentStatus");
    }
    for (final value in CashSaleCreateResponseInvoicePaymentStatusValue.values) {
      if (value.value == json) return CashSaleCreateResponseInvoicePaymentStatusKnown(value);
    }
    return CashSaleCreateResponseInvoicePaymentStatusUnknown(json);
  }
  String toJson();
}

final class CashSaleCreateResponseInvoicePaymentStatusKnown
    extends CashSaleCreateResponseInvoicePaymentStatus {
  const CashSaleCreateResponseInvoicePaymentStatusKnown(this.value);
  final CashSaleCreateResponseInvoicePaymentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponseInvoicePaymentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponseInvoicePaymentStatusKnown, value);
}

final class CashSaleCreateResponseInvoicePaymentStatusUnknown
    extends CashSaleCreateResponseInvoicePaymentStatus {
  const CashSaleCreateResponseInvoicePaymentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponseInvoicePaymentStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponseInvoicePaymentStatusUnknown, rawValue);
}
