enum ItemsControllerCreateResponseItemTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const ItemsControllerCreateResponseItemTypeValue(this.value);
  final String value;
}

sealed class ItemsControllerCreateResponseItemType {
  const ItemsControllerCreateResponseItemType();
  static const rawMaterial = ItemsControllerCreateResponseItemTypeKnown(
    ItemsControllerCreateResponseItemTypeValue.rawMaterial,
  );
  static const consumable = ItemsControllerCreateResponseItemTypeKnown(
    ItemsControllerCreateResponseItemTypeValue.consumable,
  );
  static const finishedGood = ItemsControllerCreateResponseItemTypeKnown(
    ItemsControllerCreateResponseItemTypeValue.finishedGood,
  );
  static const tradedGood = ItemsControllerCreateResponseItemTypeKnown(
    ItemsControllerCreateResponseItemTypeValue.tradedGood,
  );
  factory ItemsControllerCreateResponseItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ItemsControllerCreateResponseItemType");
    }
    for (final value in ItemsControllerCreateResponseItemTypeValue.values) {
      if (value.value == json) return ItemsControllerCreateResponseItemTypeKnown(value);
    }
    return ItemsControllerCreateResponseItemTypeUnknown(json);
  }
  String toJson();
}

final class ItemsControllerCreateResponseItemTypeKnown
    extends ItemsControllerCreateResponseItemType {
  const ItemsControllerCreateResponseItemTypeKnown(this.value);
  final ItemsControllerCreateResponseItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerCreateResponseItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ItemsControllerCreateResponseItemTypeKnown, value);
}

final class ItemsControllerCreateResponseItemTypeUnknown
    extends ItemsControllerCreateResponseItemType {
  const ItemsControllerCreateResponseItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerCreateResponseItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ItemsControllerCreateResponseItemTypeUnknown, rawValue);
}
