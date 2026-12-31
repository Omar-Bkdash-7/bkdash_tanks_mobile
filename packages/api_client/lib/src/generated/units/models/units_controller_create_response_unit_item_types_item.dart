enum UnitsControllerCreateResponseUnitItemTypesItemValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const UnitsControllerCreateResponseUnitItemTypesItemValue(this.value);
  final String value;
}

sealed class UnitsControllerCreateResponseUnitItemTypesItem {
  const UnitsControllerCreateResponseUnitItemTypesItem();
  static const rawMaterial = UnitsControllerCreateResponseUnitItemTypesItemKnown(
    UnitsControllerCreateResponseUnitItemTypesItemValue.rawMaterial,
  );
  static const consumable = UnitsControllerCreateResponseUnitItemTypesItemKnown(
    UnitsControllerCreateResponseUnitItemTypesItemValue.consumable,
  );
  static const finishedGood = UnitsControllerCreateResponseUnitItemTypesItemKnown(
    UnitsControllerCreateResponseUnitItemTypesItemValue.finishedGood,
  );
  static const tradedGood = UnitsControllerCreateResponseUnitItemTypesItemKnown(
    UnitsControllerCreateResponseUnitItemTypesItemValue.tradedGood,
  );
  factory UnitsControllerCreateResponseUnitItemTypesItem.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "UnitsControllerCreateResponseUnitItemTypesItem");
    }
    for (final value in UnitsControllerCreateResponseUnitItemTypesItemValue.values) {
      if (value.value == json) return UnitsControllerCreateResponseUnitItemTypesItemKnown(value);
    }
    return UnitsControllerCreateResponseUnitItemTypesItemUnknown(json);
  }
  String toJson();
}

final class UnitsControllerCreateResponseUnitItemTypesItemKnown
    extends UnitsControllerCreateResponseUnitItemTypesItem {
  const UnitsControllerCreateResponseUnitItemTypesItemKnown(this.value);
  final UnitsControllerCreateResponseUnitItemTypesItemValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is UnitsControllerCreateResponseUnitItemTypesItemKnown && other.value == value;
  @override
  int get hashCode => Object.hash(UnitsControllerCreateResponseUnitItemTypesItemKnown, value);
}

final class UnitsControllerCreateResponseUnitItemTypesItemUnknown
    extends UnitsControllerCreateResponseUnitItemTypesItem {
  const UnitsControllerCreateResponseUnitItemTypesItemUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is UnitsControllerCreateResponseUnitItemTypesItemUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(UnitsControllerCreateResponseUnitItemTypesItemUnknown, rawValue);
}
