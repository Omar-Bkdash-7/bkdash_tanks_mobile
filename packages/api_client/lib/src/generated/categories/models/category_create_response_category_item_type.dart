enum CategoryCreateResponseCategoryItemTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const CategoryCreateResponseCategoryItemTypeValue(this.value);
  final String value;
}

sealed class CategoryCreateResponseCategoryItemType {
  const CategoryCreateResponseCategoryItemType();
  static const rawMaterial = CategoryCreateResponseCategoryItemTypeKnown(
    CategoryCreateResponseCategoryItemTypeValue.rawMaterial,
  );
  static const consumable = CategoryCreateResponseCategoryItemTypeKnown(
    CategoryCreateResponseCategoryItemTypeValue.consumable,
  );
  static const finishedGood = CategoryCreateResponseCategoryItemTypeKnown(
    CategoryCreateResponseCategoryItemTypeValue.finishedGood,
  );
  static const tradedGood = CategoryCreateResponseCategoryItemTypeKnown(
    CategoryCreateResponseCategoryItemTypeValue.tradedGood,
  );
  factory CategoryCreateResponseCategoryItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CategoryCreateResponseCategoryItemType");
    }
    for (final value in CategoryCreateResponseCategoryItemTypeValue.values) {
      if (value.value == json) return CategoryCreateResponseCategoryItemTypeKnown(value);
    }
    return CategoryCreateResponseCategoryItemTypeUnknown(json);
  }
  String toJson();
}

final class CategoryCreateResponseCategoryItemTypeKnown
    extends CategoryCreateResponseCategoryItemType {
  const CategoryCreateResponseCategoryItemTypeKnown(this.value);
  final CategoryCreateResponseCategoryItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CategoryCreateResponseCategoryItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CategoryCreateResponseCategoryItemTypeKnown, value);
}

final class CategoryCreateResponseCategoryItemTypeUnknown
    extends CategoryCreateResponseCategoryItemType {
  const CategoryCreateResponseCategoryItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CategoryCreateResponseCategoryItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CategoryCreateResponseCategoryItemTypeUnknown, rawValue);
}
