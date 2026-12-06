enum ItemsControllerCreateRequestTypeValue {
  rawMaterial("RAW_MATERIAL"),
  consumable("CONSUMABLE"),
  finishedGood("FINISHED_GOOD"),
  tradedGood("TRADED_GOOD");

  const ItemsControllerCreateRequestTypeValue(this.value);
  final String value;
}

sealed class ItemsControllerCreateRequestType {
  const ItemsControllerCreateRequestType();
  static const rawMaterial = ItemsControllerCreateRequestTypeKnown(
    ItemsControllerCreateRequestTypeValue.rawMaterial,
  );
  static const consumable = ItemsControllerCreateRequestTypeKnown(
    ItemsControllerCreateRequestTypeValue.consumable,
  );
  static const finishedGood = ItemsControllerCreateRequestTypeKnown(
    ItemsControllerCreateRequestTypeValue.finishedGood,
  );
  static const tradedGood = ItemsControllerCreateRequestTypeKnown(
    ItemsControllerCreateRequestTypeValue.tradedGood,
  );
  factory ItemsControllerCreateRequestType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ItemsControllerCreateRequestType");
    }
    for (final value in ItemsControllerCreateRequestTypeValue.values) {
      if (value.value == json) return ItemsControllerCreateRequestTypeKnown(value);
    }
    return ItemsControllerCreateRequestTypeUnknown(json);
  }
  String toJson();
}

final class ItemsControllerCreateRequestTypeKnown extends ItemsControllerCreateRequestType {
  const ItemsControllerCreateRequestTypeKnown(this.value);
  final ItemsControllerCreateRequestTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerCreateRequestTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ItemsControllerCreateRequestTypeKnown, value);
}

final class ItemsControllerCreateRequestTypeUnknown extends ItemsControllerCreateRequestType {
  const ItemsControllerCreateRequestTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerCreateRequestTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ItemsControllerCreateRequestTypeUnknown, rawValue);
}
