enum CashSaleCreateRequestMethodValue {
  cash("CASH"),
  bankTransfer("BANK_TRANSFER"),
  other("OTHER");

  const CashSaleCreateRequestMethodValue(this.value);
  final String value;
}

sealed class CashSaleCreateRequestMethod {
  const CashSaleCreateRequestMethod();
  static const cash = CashSaleCreateRequestMethodKnown(CashSaleCreateRequestMethodValue.cash);
  static const bankTransfer = CashSaleCreateRequestMethodKnown(
    CashSaleCreateRequestMethodValue.bankTransfer,
  );
  static const other = CashSaleCreateRequestMethodKnown(CashSaleCreateRequestMethodValue.other);
  factory CashSaleCreateRequestMethod.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CashSaleCreateRequestMethod");
    }
    for (final value in CashSaleCreateRequestMethodValue.values) {
      if (value.value == json) return CashSaleCreateRequestMethodKnown(value);
    }
    return CashSaleCreateRequestMethodUnknown(json);
  }
  String toJson();
}

final class CashSaleCreateRequestMethodKnown extends CashSaleCreateRequestMethod {
  const CashSaleCreateRequestMethodKnown(this.value);
  final CashSaleCreateRequestMethodValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateRequestMethodKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CashSaleCreateRequestMethodKnown, value);
}

final class CashSaleCreateRequestMethodUnknown extends CashSaleCreateRequestMethod {
  const CashSaleCreateRequestMethodUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CashSaleCreateRequestMethodUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CashSaleCreateRequestMethodUnknown, rawValue);
}
