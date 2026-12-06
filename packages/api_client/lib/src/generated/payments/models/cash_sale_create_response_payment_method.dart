enum CashSaleCreateResponsePaymentMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const CashSaleCreateResponsePaymentMethodValue(this.value);
  final String value;
}

sealed class CashSaleCreateResponsePaymentMethod {
  const CashSaleCreateResponsePaymentMethod();
  static const cash = CashSaleCreateResponsePaymentMethodKnown(
    CashSaleCreateResponsePaymentMethodValue.cash,
  );
  static const bankTransfer = CashSaleCreateResponsePaymentMethodKnown(
    CashSaleCreateResponsePaymentMethodValue.bankTransfer,
  );
  static const other = CashSaleCreateResponsePaymentMethodKnown(
    CashSaleCreateResponsePaymentMethodValue.other,
  );
  factory CashSaleCreateResponsePaymentMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CashSaleCreateResponsePaymentMethod");
    }
    for (final value in CashSaleCreateResponsePaymentMethodValue.values) {
      if (value.value == json) return CashSaleCreateResponsePaymentMethodKnown(value);
    }
    return CashSaleCreateResponsePaymentMethodUnknown(json);
  }
  String toJson();
}

final class CashSaleCreateResponsePaymentMethodKnown extends CashSaleCreateResponsePaymentMethod {
  const CashSaleCreateResponsePaymentMethodKnown(this.value);
  final CashSaleCreateResponsePaymentMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponsePaymentMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponsePaymentMethodKnown, value);
}

final class CashSaleCreateResponsePaymentMethodUnknown extends CashSaleCreateResponsePaymentMethod {
  const CashSaleCreateResponsePaymentMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateResponsePaymentMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CashSaleCreateResponsePaymentMethodUnknown, rawValue);
}
