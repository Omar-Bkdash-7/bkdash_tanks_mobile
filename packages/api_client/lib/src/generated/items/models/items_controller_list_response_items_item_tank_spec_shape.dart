enum ItemsControllerListResponseItemsItemTankSpecShapeValue {
  verticalCylinder("VERTICAL_CYLINDER"),
  horizontalCylinder("HORIZONTAL_CYLINDER"),
  rectangular("RECTANGULAR"),
  conical("CONICAL"),
  other("OTHER");

  const ItemsControllerListResponseItemsItemTankSpecShapeValue(this.value);
  final String value;
}

sealed class ItemsControllerListResponseItemsItemTankSpecShape {
  const ItemsControllerListResponseItemsItemTankSpecShape();
  static const verticalCylinder = ItemsControllerListResponseItemsItemTankSpecShapeKnown(
    ItemsControllerListResponseItemsItemTankSpecShapeValue.verticalCylinder,
  );
  static const horizontalCylinder = ItemsControllerListResponseItemsItemTankSpecShapeKnown(
    ItemsControllerListResponseItemsItemTankSpecShapeValue.horizontalCylinder,
  );
  static const rectangular = ItemsControllerListResponseItemsItemTankSpecShapeKnown(
    ItemsControllerListResponseItemsItemTankSpecShapeValue.rectangular,
  );
  static const conical = ItemsControllerListResponseItemsItemTankSpecShapeKnown(
    ItemsControllerListResponseItemsItemTankSpecShapeValue.conical,
  );
  static const other = ItemsControllerListResponseItemsItemTankSpecShapeKnown(
    ItemsControllerListResponseItemsItemTankSpecShapeValue.other,
  );
  factory ItemsControllerListResponseItemsItemTankSpecShape.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ItemsControllerListResponseItemsItemTankSpecShape");
    }
    for (final value in ItemsControllerListResponseItemsItemTankSpecShapeValue.values) {
      if (value.value == json) return ItemsControllerListResponseItemsItemTankSpecShapeKnown(value);
    }
    return ItemsControllerListResponseItemsItemTankSpecShapeUnknown(json);
  }
  String toJson();
}

final class ItemsControllerListResponseItemsItemTankSpecShapeKnown
    extends ItemsControllerListResponseItemsItemTankSpecShape {
  const ItemsControllerListResponseItemsItemTankSpecShapeKnown(this.value);
  final ItemsControllerListResponseItemsItemTankSpecShapeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerListResponseItemsItemTankSpecShapeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ItemsControllerListResponseItemsItemTankSpecShapeKnown, value);
}

final class ItemsControllerListResponseItemsItemTankSpecShapeUnknown
    extends ItemsControllerListResponseItemsItemTankSpecShape {
  const ItemsControllerListResponseItemsItemTankSpecShapeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerListResponseItemsItemTankSpecShapeUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(ItemsControllerListResponseItemsItemTankSpecShapeUnknown, rawValue);
}
