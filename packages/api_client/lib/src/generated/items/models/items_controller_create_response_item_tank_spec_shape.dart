enum ItemsControllerCreateResponseItemTankSpecShapeValue {
  verticalCylinder("VERTICAL_CYLINDER"),
  horizontalCylinder("HORIZONTAL_CYLINDER"),
  rectangular("RECTANGULAR"),
  conical("CONICAL"),
  other("OTHER");

  const ItemsControllerCreateResponseItemTankSpecShapeValue(this.value);
  final String value;
}

sealed class ItemsControllerCreateResponseItemTankSpecShape {
  const ItemsControllerCreateResponseItemTankSpecShape();
  static const verticalCylinder = ItemsControllerCreateResponseItemTankSpecShapeKnown(
    ItemsControllerCreateResponseItemTankSpecShapeValue.verticalCylinder,
  );
  static const horizontalCylinder = ItemsControllerCreateResponseItemTankSpecShapeKnown(
    ItemsControllerCreateResponseItemTankSpecShapeValue.horizontalCylinder,
  );
  static const rectangular = ItemsControllerCreateResponseItemTankSpecShapeKnown(
    ItemsControllerCreateResponseItemTankSpecShapeValue.rectangular,
  );
  static const conical = ItemsControllerCreateResponseItemTankSpecShapeKnown(
    ItemsControllerCreateResponseItemTankSpecShapeValue.conical,
  );
  static const other = ItemsControllerCreateResponseItemTankSpecShapeKnown(
    ItemsControllerCreateResponseItemTankSpecShapeValue.other,
  );
  factory ItemsControllerCreateResponseItemTankSpecShape.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ItemsControllerCreateResponseItemTankSpecShape");
    }
    for (final value in ItemsControllerCreateResponseItemTankSpecShapeValue.values) {
      if (value.value == json) return ItemsControllerCreateResponseItemTankSpecShapeKnown(value);
    }
    return ItemsControllerCreateResponseItemTankSpecShapeUnknown(json);
  }
  String toJson();
}

final class ItemsControllerCreateResponseItemTankSpecShapeKnown
    extends ItemsControllerCreateResponseItemTankSpecShape {
  const ItemsControllerCreateResponseItemTankSpecShapeKnown(this.value);
  final ItemsControllerCreateResponseItemTankSpecShapeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerCreateResponseItemTankSpecShapeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ItemsControllerCreateResponseItemTankSpecShapeKnown, value);
}

final class ItemsControllerCreateResponseItemTankSpecShapeUnknown
    extends ItemsControllerCreateResponseItemTankSpecShape {
  const ItemsControllerCreateResponseItemTankSpecShapeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerCreateResponseItemTankSpecShapeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ItemsControllerCreateResponseItemTankSpecShapeUnknown, rawValue);
}
