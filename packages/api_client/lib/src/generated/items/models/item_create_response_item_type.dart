enum ItemCreateResponseItemTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const ItemCreateResponseItemTypeValue(this.value);
  final String value;
}

sealed class ItemCreateResponseItemType {
  const ItemCreateResponseItemType();
  static const rawMaterial = ItemCreateResponseItemTypeKnown(
    ItemCreateResponseItemTypeValue.rawMaterial,
  );
  static const consumable = ItemCreateResponseItemTypeKnown(
    ItemCreateResponseItemTypeValue.consumable,
  );
  static const finishedGood = ItemCreateResponseItemTypeKnown(
    ItemCreateResponseItemTypeValue.finishedGood,
  );
  static const tradedGood = ItemCreateResponseItemTypeKnown(
    ItemCreateResponseItemTypeValue.tradedGood,
  );
  factory ItemCreateResponseItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ItemCreateResponseItemType");
    }
    for (final value in ItemCreateResponseItemTypeValue.values) {
      if (value.value == json) return ItemCreateResponseItemTypeKnown(value);
    }
    return ItemCreateResponseItemTypeUnknown(json);
  }
  String toJson();
}

final class ItemCreateResponseItemTypeKnown extends ItemCreateResponseItemType {
  const ItemCreateResponseItemTypeKnown(this.value);
  final ItemCreateResponseItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ItemCreateResponseItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ItemCreateResponseItemTypeKnown, value);
}

final class ItemCreateResponseItemTypeUnknown extends ItemCreateResponseItemType {
  const ItemCreateResponseItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ItemCreateResponseItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ItemCreateResponseItemTypeUnknown, rawValue);
}
