enum ItemsControllerListResponseItemsItemTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const ItemsControllerListResponseItemsItemTypeValue(this.value);
  final String value;
}

sealed class ItemsControllerListResponseItemsItemType {
  const ItemsControllerListResponseItemsItemType();
  static const rawMaterial = ItemsControllerListResponseItemsItemTypeKnown(
    ItemsControllerListResponseItemsItemTypeValue.rawMaterial,
  );
  static const consumable = ItemsControllerListResponseItemsItemTypeKnown(
    ItemsControllerListResponseItemsItemTypeValue.consumable,
  );
  static const finishedGood = ItemsControllerListResponseItemsItemTypeKnown(
    ItemsControllerListResponseItemsItemTypeValue.finishedGood,
  );
  static const tradedGood = ItemsControllerListResponseItemsItemTypeKnown(
    ItemsControllerListResponseItemsItemTypeValue.tradedGood,
  );
  factory ItemsControllerListResponseItemsItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ItemsControllerListResponseItemsItemType");
    }
    for (final value in ItemsControllerListResponseItemsItemTypeValue.values) {
      if (value.value == json) return ItemsControllerListResponseItemsItemTypeKnown(value);
    }
    return ItemsControllerListResponseItemsItemTypeUnknown(json);
  }
  String toJson();
}

final class ItemsControllerListResponseItemsItemTypeKnown
    extends ItemsControllerListResponseItemsItemType {
  const ItemsControllerListResponseItemsItemTypeKnown(this.value);
  final ItemsControllerListResponseItemsItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerListResponseItemsItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ItemsControllerListResponseItemsItemTypeKnown, value);
}

final class ItemsControllerListResponseItemsItemTypeUnknown
    extends ItemsControllerListResponseItemsItemType {
  const ItemsControllerListResponseItemsItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerListResponseItemsItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ItemsControllerListResponseItemsItemTypeUnknown, rawValue);
}
