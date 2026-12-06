enum StockControllerBalancesResponseBalancesItemTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const StockControllerBalancesResponseBalancesItemTypeValue(this.value);
  final String value;
}

sealed class StockControllerBalancesResponseBalancesItemType {
  const StockControllerBalancesResponseBalancesItemType();
  static const rawMaterial = StockControllerBalancesResponseBalancesItemTypeKnown(
    StockControllerBalancesResponseBalancesItemTypeValue.rawMaterial,
  );
  static const consumable = StockControllerBalancesResponseBalancesItemTypeKnown(
    StockControllerBalancesResponseBalancesItemTypeValue.consumable,
  );
  static const finishedGood = StockControllerBalancesResponseBalancesItemTypeKnown(
    StockControllerBalancesResponseBalancesItemTypeValue.finishedGood,
  );
  static const tradedGood = StockControllerBalancesResponseBalancesItemTypeKnown(
    StockControllerBalancesResponseBalancesItemTypeValue.tradedGood,
  );
  factory StockControllerBalancesResponseBalancesItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "StockControllerBalancesResponseBalancesItemType");
    }
    for (final value in StockControllerBalancesResponseBalancesItemTypeValue.values) {
      if (value.value == json) return StockControllerBalancesResponseBalancesItemTypeKnown(value);
    }
    return StockControllerBalancesResponseBalancesItemTypeUnknown(json);
  }
  String toJson();
}

final class StockControllerBalancesResponseBalancesItemTypeKnown
    extends StockControllerBalancesResponseBalancesItemType {
  const StockControllerBalancesResponseBalancesItemTypeKnown(this.value);
  final StockControllerBalancesResponseBalancesItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is StockControllerBalancesResponseBalancesItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(StockControllerBalancesResponseBalancesItemTypeKnown, value);
}

final class StockControllerBalancesResponseBalancesItemTypeUnknown
    extends StockControllerBalancesResponseBalancesItemType {
  const StockControllerBalancesResponseBalancesItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is StockControllerBalancesResponseBalancesItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(StockControllerBalancesResponseBalancesItemTypeUnknown, rawValue);
}
