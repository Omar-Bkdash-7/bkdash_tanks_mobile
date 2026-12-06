enum CashSaleCreateResponseInvoiceStatusValue {
  draft("DRAFT"),
  confirming("CONFIRMING"),
  confirmed("CONFIRMED"),
  rejected("REJECTED"),
  cancelled("CANCELLED");

  const CashSaleCreateResponseInvoiceStatusValue(this.value);
  final String value;
}

sealed class CashSaleCreateResponseInvoiceStatus {
  const CashSaleCreateResponseInvoiceStatus();
  static const draft = CashSaleCreateResponseInvoiceStatusKnown(
    CashSaleCreateResponseInvoiceStatusValue.draft,
  );
  static const confirming = CashSaleCreateResponseInvoiceStatusKnown(
    CashSaleCreateResponseInvoiceStatusValue.confirming,
  );
  static const confirmed = CashSaleCreateResponseInvoiceStatusKnown(
    CashSaleCreateResponseInvoiceStatusValue.confirmed,
  );
  static const rejected = CashSaleCreateResponseInvoiceStatusKnown(
    CashSaleCreateResponseInvoiceStatusValue.rejected,
  );
  static const cancelled = CashSaleCreateResponseInvoiceStatusKnown(
    CashSaleCreateResponseInvoiceStatusValue.cancelled,
  );
  factory CashSaleCreateResponseInvoiceStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CashSaleCreateResponseInvoiceStatus");
    }
    for (final value in CashSaleCreateResponseInvoiceStatusValue.values) {
      if (value.value == json) return CashSaleCreateResponseInvoiceStatusKnown(value);
    }
    return CashSaleCreateResponseInvoiceStatusUnknown(json);
  }
  String toJson();
}

final class CashSaleCreateResponseInvoiceStatusKnown extends CashSaleCreateResponseInvoiceStatus {
  const CashSaleCreateResponseInvoiceStatusKnown(this.value);
  final CashSaleCreateResponseInvoiceStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponseInvoiceStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponseInvoiceStatusKnown, value);
}

final class CashSaleCreateResponseInvoiceStatusUnknown extends CashSaleCreateResponseInvoiceStatus {
  const CashSaleCreateResponseInvoiceStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponseInvoiceStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponseInvoiceStatusUnknown, rawValue);
}
