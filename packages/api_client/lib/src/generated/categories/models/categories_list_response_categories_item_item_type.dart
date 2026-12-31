enum CategoriesListResponseCategoriesItemItemTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const CategoriesListResponseCategoriesItemItemTypeValue(this.value);
  final String value;
}

sealed class CategoriesListResponseCategoriesItemItemType {
  const CategoriesListResponseCategoriesItemItemType();
  static const rawMaterial = CategoriesListResponseCategoriesItemItemTypeKnown(
    CategoriesListResponseCategoriesItemItemTypeValue.rawMaterial,
  );
  static const consumable = CategoriesListResponseCategoriesItemItemTypeKnown(
    CategoriesListResponseCategoriesItemItemTypeValue.consumable,
  );
  static const finishedGood = CategoriesListResponseCategoriesItemItemTypeKnown(
    CategoriesListResponseCategoriesItemItemTypeValue.finishedGood,
  );
  static const tradedGood = CategoriesListResponseCategoriesItemItemTypeKnown(
    CategoriesListResponseCategoriesItemItemTypeValue.tradedGood,
  );
  factory CategoriesListResponseCategoriesItemItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CategoriesListResponseCategoriesItemItemType");
    }
    for (final value in CategoriesListResponseCategoriesItemItemTypeValue.values) {
      if (value.value == json) return CategoriesListResponseCategoriesItemItemTypeKnown(value);
    }
    return CategoriesListResponseCategoriesItemItemTypeUnknown(json);
  }
  String toJson();
}

final class CategoriesListResponseCategoriesItemItemTypeKnown
    extends CategoriesListResponseCategoriesItemItemType {
  const CategoriesListResponseCategoriesItemItemTypeKnown(this.value);
  final CategoriesListResponseCategoriesItemItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CategoriesListResponseCategoriesItemItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CategoriesListResponseCategoriesItemItemTypeKnown, value);
}

final class CategoriesListResponseCategoriesItemItemTypeUnknown
    extends CategoriesListResponseCategoriesItemItemType {
  const CategoriesListResponseCategoriesItemItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CategoriesListResponseCategoriesItemItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CategoriesListResponseCategoriesItemItemTypeUnknown, rawValue);
}
