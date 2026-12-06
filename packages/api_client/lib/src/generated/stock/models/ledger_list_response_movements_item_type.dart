enum LedgerListResponseMovementsItemTypeValue {
  opening("OPENING"),
  purchase("PURCHASE"),
  productionConsume("PRODUCTION_CONSUME"),
  productionOutput("PRODUCTION_OUTPUT"),
  fuelConsumption("FUEL_CONSUMPTION"),
  sale("SALE"),
  saleReturn("SALE_RETURN"),
  adjustment("ADJUSTMENT");

  const LedgerListResponseMovementsItemTypeValue(this.value);
  final String value;
}

sealed class LedgerListResponseMovementsItemType {
  const LedgerListResponseMovementsItemType();
  static const opening = LedgerListResponseMovementsItemTypeKnown(
    LedgerListResponseMovementsItemTypeValue.opening,
  );
  static const purchase = LedgerListResponseMovementsItemTypeKnown(
    LedgerListResponseMovementsItemTypeValue.purchase,
  );
  static const productionConsume = LedgerListResponseMovementsItemTypeKnown(
    LedgerListResponseMovementsItemTypeValue.productionConsume,
  );
  static const productionOutput = LedgerListResponseMovementsItemTypeKnown(
    LedgerListResponseMovementsItemTypeValue.productionOutput,
  );
  static const fuelConsumption = LedgerListResponseMovementsItemTypeKnown(
    LedgerListResponseMovementsItemTypeValue.fuelConsumption,
  );
  static const sale = LedgerListResponseMovementsItemTypeKnown(
    LedgerListResponseMovementsItemTypeValue.sale,
  );
  static const saleReturn = LedgerListResponseMovementsItemTypeKnown(
    LedgerListResponseMovementsItemTypeValue.saleReturn,
  );
  static const adjustment = LedgerListResponseMovementsItemTypeKnown(
    LedgerListResponseMovementsItemTypeValue.adjustment,
  );
  factory LedgerListResponseMovementsItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "LedgerListResponseMovementsItemType");
    }
    for (final value in LedgerListResponseMovementsItemTypeValue.values) {
      if (value.value == json) return LedgerListResponseMovementsItemTypeKnown(value);
    }
    return LedgerListResponseMovementsItemTypeUnknown(json);
  }
  String toJson();
}

final class LedgerListResponseMovementsItemTypeKnown extends LedgerListResponseMovementsItemType {
  const LedgerListResponseMovementsItemTypeKnown(this.value);
  final LedgerListResponseMovementsItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is LedgerListResponseMovementsItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(LedgerListResponseMovementsItemTypeKnown, value);
}

final class LedgerListResponseMovementsItemTypeUnknown extends LedgerListResponseMovementsItemType {
  const LedgerListResponseMovementsItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is LedgerListResponseMovementsItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(LedgerListResponseMovementsItemTypeUnknown, rawValue);
}
