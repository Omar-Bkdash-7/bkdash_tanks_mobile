enum CashSaleCreateResponsePaymentStatusValue {
  confirmed("CONFIRMED"),
  voided("VOIDED");

  const CashSaleCreateResponsePaymentStatusValue(this.value);
  final String value;
}

sealed class CashSaleCreateResponsePaymentStatus {
  const CashSaleCreateResponsePaymentStatus();
  static const confirmed = CashSaleCreateResponsePaymentStatusKnown(
    CashSaleCreateResponsePaymentStatusValue.confirmed,
  );
  static const voided = CashSaleCreateResponsePaymentStatusKnown(
    CashSaleCreateResponsePaymentStatusValue.voided,
  );
  factory CashSaleCreateResponsePaymentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CashSaleCreateResponsePaymentStatus");
    }
    for (final value in CashSaleCreateResponsePaymentStatusValue.values) {
      if (value.value == json) return CashSaleCreateResponsePaymentStatusKnown(value);
    }
    return CashSaleCreateResponsePaymentStatusUnknown(json);
  }
  String toJson();
}

final class CashSaleCreateResponsePaymentStatusKnown extends CashSaleCreateResponsePaymentStatus {
  const CashSaleCreateResponsePaymentStatusKnown(this.value);
  final CashSaleCreateResponsePaymentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponsePaymentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponsePaymentStatusKnown, value);
}

final class CashSaleCreateResponsePaymentStatusUnknown extends CashSaleCreateResponsePaymentStatus {
  const CashSaleCreateResponsePaymentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponsePaymentStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponsePaymentStatusUnknown, rawValue);
}
