enum CategoriesControllerCreateRequestItemTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const CategoriesControllerCreateRequestItemTypeValue(this.value);
  final String value;
}

sealed class CategoriesControllerCreateRequestItemType {
  const CategoriesControllerCreateRequestItemType();
  static const rawMaterial = CategoriesControllerCreateRequestItemTypeKnown(
    CategoriesControllerCreateRequestItemTypeValue.rawMaterial,
  );
  static const consumable = CategoriesControllerCreateRequestItemTypeKnown(
    CategoriesControllerCreateRequestItemTypeValue.consumable,
  );
  static const finishedGood = CategoriesControllerCreateRequestItemTypeKnown(
    CategoriesControllerCreateRequestItemTypeValue.finishedGood,
  );
  static const tradedGood = CategoriesControllerCreateRequestItemTypeKnown(
    CategoriesControllerCreateRequestItemTypeValue.tradedGood,
  );
  factory CategoriesControllerCreateRequestItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CategoriesControllerCreateRequestItemType");
    }
    for (final value in CategoriesControllerCreateRequestItemTypeValue.values) {
      if (value.value == json) return CategoriesControllerCreateRequestItemTypeKnown(value);
    }
    return CategoriesControllerCreateRequestItemTypeUnknown(json);
  }
  String toJson();
}

final class CategoriesControllerCreateRequestItemTypeKnown
    extends CategoriesControllerCreateRequestItemType {
  const CategoriesControllerCreateRequestItemTypeKnown(this.value);
  final CategoriesControllerCreateRequestItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CategoriesControllerCreateRequestItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CategoriesControllerCreateRequestItemTypeKnown, value);
}

final class CategoriesControllerCreateRequestItemTypeUnknown
    extends CategoriesControllerCreateRequestItemType {
  const CategoriesControllerCreateRequestItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CategoriesControllerCreateRequestItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CategoriesControllerCreateRequestItemTypeUnknown, rawValue);
}
