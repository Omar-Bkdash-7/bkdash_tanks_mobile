enum UnitUpdateRequestItemTypesItemValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const UnitUpdateRequestItemTypesItemValue(this.value);
  final String value;
}

sealed class UnitUpdateRequestItemTypesItem {
  const UnitUpdateRequestItemTypesItem();
  static const rawMaterial = UnitUpdateRequestItemTypesItemKnown(
    UnitUpdateRequestItemTypesItemValue.rawMaterial,
  );
  static const consumable = UnitUpdateRequestItemTypesItemKnown(
    UnitUpdateRequestItemTypesItemValue.consumable,
  );
  static const finishedGood = UnitUpdateRequestItemTypesItemKnown(
    UnitUpdateRequestItemTypesItemValue.finishedGood,
  );
  static const tradedGood = UnitUpdateRequestItemTypesItemKnown(
    UnitUpdateRequestItemTypesItemValue.tradedGood,
  );
  factory UnitUpdateRequestItemTypesItem.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UnitUpdateRequestItemTypesItem");
    }
    for (final value in UnitUpdateRequestItemTypesItemValue.values) {
      if (value.value == json) return UnitUpdateRequestItemTypesItemKnown(value);
    }
    return UnitUpdateRequestItemTypesItemUnknown(json);
  }
  String toJson();
}

final class UnitUpdateRequestItemTypesItemKnown extends UnitUpdateRequestItemTypesItem {
  const UnitUpdateRequestItemTypesItemKnown(this.value);
  final UnitUpdateRequestItemTypesItemValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UnitUpdateRequestItemTypesItemKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UnitUpdateRequestItemTypesItemKnown, value);
}

final class UnitUpdateRequestItemTypesItemUnknown extends UnitUpdateRequestItemTypesItem {
  const UnitUpdateRequestItemTypesItemUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UnitUpdateRequestItemTypesItemUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UnitUpdateRequestItemTypesItemUnknown, rawValue);
}
