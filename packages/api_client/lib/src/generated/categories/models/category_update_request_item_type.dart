enum CategoryUpdateRequestItemTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const CategoryUpdateRequestItemTypeValue(this.value);
  final String value;
}

sealed class CategoryUpdateRequestItemType {
  const CategoryUpdateRequestItemType();
  static const rawMaterial = CategoryUpdateRequestItemTypeKnown(
    CategoryUpdateRequestItemTypeValue.rawMaterial,
  );
  static const consumable = CategoryUpdateRequestItemTypeKnown(
    CategoryUpdateRequestItemTypeValue.consumable,
  );
  static const finishedGood = CategoryUpdateRequestItemTypeKnown(
    CategoryUpdateRequestItemTypeValue.finishedGood,
  );
  static const tradedGood = CategoryUpdateRequestItemTypeKnown(
    CategoryUpdateRequestItemTypeValue.tradedGood,
  );
  factory CategoryUpdateRequestItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CategoryUpdateRequestItemType");
    }
    for (final value in CategoryUpdateRequestItemTypeValue.values) {
      if (value.value == json) return CategoryUpdateRequestItemTypeKnown(value);
    }
    return CategoryUpdateRequestItemTypeUnknown(json);
  }
  String toJson();
}

final class CategoryUpdateRequestItemTypeKnown extends CategoryUpdateRequestItemType {
  const CategoryUpdateRequestItemTypeKnown(this.value);
  final CategoryUpdateRequestItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CategoryUpdateRequestItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CategoryUpdateRequestItemTypeKnown, value);
}

final class CategoryUpdateRequestItemTypeUnknown extends CategoryUpdateRequestItemType {
  const CategoryUpdateRequestItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CategoryUpdateRequestItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(CategoryUpdateRequestItemTypeUnknown, rawValue);
}
