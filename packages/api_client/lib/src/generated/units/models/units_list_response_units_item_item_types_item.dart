enum UnitsListResponseUnitsItemItemTypesItemValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const UnitsListResponseUnitsItemItemTypesItemValue(this.value);
  final String value;
}

sealed class UnitsListResponseUnitsItemItemTypesItem {
  const UnitsListResponseUnitsItemItemTypesItem();
  static const rawMaterial = UnitsListResponseUnitsItemItemTypesItemKnown(
    UnitsListResponseUnitsItemItemTypesItemValue.rawMaterial,
  );
  static const consumable = UnitsListResponseUnitsItemItemTypesItemKnown(
    UnitsListResponseUnitsItemItemTypesItemValue.consumable,
  );
  static const finishedGood = UnitsListResponseUnitsItemItemTypesItemKnown(
    UnitsListResponseUnitsItemItemTypesItemValue.finishedGood,
  );
  static const tradedGood = UnitsListResponseUnitsItemItemTypesItemKnown(
    UnitsListResponseUnitsItemItemTypesItemValue.tradedGood,
  );
  factory UnitsListResponseUnitsItemItemTypesItem.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UnitsListResponseUnitsItemItemTypesItem");
    }
    for (final value in UnitsListResponseUnitsItemItemTypesItemValue.values) {
      if (value.value == json) return UnitsListResponseUnitsItemItemTypesItemKnown(value);
    }
    return UnitsListResponseUnitsItemItemTypesItemUnknown(json);
  }
  String toJson();
}

final class UnitsListResponseUnitsItemItemTypesItemKnown
    extends UnitsListResponseUnitsItemItemTypesItem {
  const UnitsListResponseUnitsItemItemTypesItemKnown(this.value);
  final UnitsListResponseUnitsItemItemTypesItemValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UnitsListResponseUnitsItemItemTypesItemKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UnitsListResponseUnitsItemItemTypesItemKnown, value);
}

final class UnitsListResponseUnitsItemItemTypesItemUnknown
    extends UnitsListResponseUnitsItemItemTypesItem {
  const UnitsListResponseUnitsItemItemTypesItemUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UnitsListResponseUnitsItemItemTypesItemUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UnitsListResponseUnitsItemItemTypesItemUnknown, rawValue);
}
