enum UnitsControllerCreateRequestItemTypesItemValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const UnitsControllerCreateRequestItemTypesItemValue(this.value);
  final String value;
}

sealed class UnitsControllerCreateRequestItemTypesItem {
  const UnitsControllerCreateRequestItemTypesItem();
  static const rawMaterial = UnitsControllerCreateRequestItemTypesItemKnown(
    UnitsControllerCreateRequestItemTypesItemValue.rawMaterial,
  );
  static const consumable = UnitsControllerCreateRequestItemTypesItemKnown(
    UnitsControllerCreateRequestItemTypesItemValue.consumable,
  );
  static const finishedGood = UnitsControllerCreateRequestItemTypesItemKnown(
    UnitsControllerCreateRequestItemTypesItemValue.finishedGood,
  );
  static const tradedGood = UnitsControllerCreateRequestItemTypesItemKnown(
    UnitsControllerCreateRequestItemTypesItemValue.tradedGood,
  );
  factory UnitsControllerCreateRequestItemTypesItem.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UnitsControllerCreateRequestItemTypesItem");
    }
    for (final value in UnitsControllerCreateRequestItemTypesItemValue.values) {
      if (value.value == json) return UnitsControllerCreateRequestItemTypesItemKnown(value);
    }
    return UnitsControllerCreateRequestItemTypesItemUnknown(json);
  }
  String toJson();
}

final class UnitsControllerCreateRequestItemTypesItemKnown
    extends UnitsControllerCreateRequestItemTypesItem {
  const UnitsControllerCreateRequestItemTypesItemKnown(this.value);
  final UnitsControllerCreateRequestItemTypesItemValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UnitsControllerCreateRequestItemTypesItemKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UnitsControllerCreateRequestItemTypesItemKnown, value);
}

final class UnitsControllerCreateRequestItemTypesItemUnknown
    extends UnitsControllerCreateRequestItemTypesItem {
  const UnitsControllerCreateRequestItemTypesItemUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UnitsControllerCreateRequestItemTypesItemUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UnitsControllerCreateRequestItemTypesItemUnknown, rawValue);
}
