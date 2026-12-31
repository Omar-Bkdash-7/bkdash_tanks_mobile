enum CategoriesControllerUpdateResponseCategoryItemTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const CategoriesControllerUpdateResponseCategoryItemTypeValue(this.value);
  final String value;
}

sealed class CategoriesControllerUpdateResponseCategoryItemType {
  const CategoriesControllerUpdateResponseCategoryItemType();
  static const rawMaterial = CategoriesControllerUpdateResponseCategoryItemTypeKnown(
    CategoriesControllerUpdateResponseCategoryItemTypeValue.rawMaterial,
  );
  static const consumable = CategoriesControllerUpdateResponseCategoryItemTypeKnown(
    CategoriesControllerUpdateResponseCategoryItemTypeValue.consumable,
  );
  static const finishedGood = CategoriesControllerUpdateResponseCategoryItemTypeKnown(
    CategoriesControllerUpdateResponseCategoryItemTypeValue.finishedGood,
  );
  static const tradedGood = CategoriesControllerUpdateResponseCategoryItemTypeKnown(
    CategoriesControllerUpdateResponseCategoryItemTypeValue.tradedGood,
  );
  factory CategoriesControllerUpdateResponseCategoryItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CategoriesControllerUpdateResponseCategoryItemType");
    }
    for (final value in CategoriesControllerUpdateResponseCategoryItemTypeValue.values) {
      if (value.value == json)
        return CategoriesControllerUpdateResponseCategoryItemTypeKnown(value);
    }
    return CategoriesControllerUpdateResponseCategoryItemTypeUnknown(json);
  }
  String toJson();
}

final class CategoriesControllerUpdateResponseCategoryItemTypeKnown
    extends CategoriesControllerUpdateResponseCategoryItemType {
  const CategoriesControllerUpdateResponseCategoryItemTypeKnown(this.value);
  final CategoriesControllerUpdateResponseCategoryItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CategoriesControllerUpdateResponseCategoryItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CategoriesControllerUpdateResponseCategoryItemTypeKnown, value);
}

final class CategoriesControllerUpdateResponseCategoryItemTypeUnknown
    extends CategoriesControllerUpdateResponseCategoryItemType {
  const CategoriesControllerUpdateResponseCategoryItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CategoriesControllerUpdateResponseCategoryItemTypeUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(CategoriesControllerUpdateResponseCategoryItemTypeUnknown, rawValue);
}
