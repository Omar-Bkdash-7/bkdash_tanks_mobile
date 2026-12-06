enum ItemCreateResponseItemTankSpecShapeValue {
  verticalCylinder("VERTICAL_CYLINDER"),
  horizontalCylinder("HORIZONTAL_CYLINDER"),
  rectangular("RECTANGULAR"),
  conical("CONICAL"),
  other("OTHER");

  const ItemCreateResponseItemTankSpecShapeValue(this.value);
  final String value;
}

sealed class ItemCreateResponseItemTankSpecShape {
  const ItemCreateResponseItemTankSpecShape();
  static const verticalCylinder = ItemCreateResponseItemTankSpecShapeKnown(
    ItemCreateResponseItemTankSpecShapeValue.verticalCylinder,
  );
  static const horizontalCylinder = ItemCreateResponseItemTankSpecShapeKnown(
    ItemCreateResponseItemTankSpecShapeValue.horizontalCylinder,
  );
  static const rectangular = ItemCreateResponseItemTankSpecShapeKnown(
    ItemCreateResponseItemTankSpecShapeValue.rectangular,
  );
  static const conical = ItemCreateResponseItemTankSpecShapeKnown(
    ItemCreateResponseItemTankSpecShapeValue.conical,
  );
  static const other = ItemCreateResponseItemTankSpecShapeKnown(
    ItemCreateResponseItemTankSpecShapeValue.other,
  );
  factory ItemCreateResponseItemTankSpecShape.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ItemCreateResponseItemTankSpecShape");
    }
    for (final value in ItemCreateResponseItemTankSpecShapeValue.values) {
      if (value.value == json) return ItemCreateResponseItemTankSpecShapeKnown(value);
    }
    return ItemCreateResponseItemTankSpecShapeUnknown(json);
  }
  String toJson();
}

final class ItemCreateResponseItemTankSpecShapeKnown extends ItemCreateResponseItemTankSpecShape {
  const ItemCreateResponseItemTankSpecShapeKnown(this.value);
  final ItemCreateResponseItemTankSpecShapeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ItemCreateResponseItemTankSpecShapeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ItemCreateResponseItemTankSpecShapeKnown, value);
}

final class ItemCreateResponseItemTankSpecShapeUnknown extends ItemCreateResponseItemTankSpecShape {
  const ItemCreateResponseItemTankSpecShapeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ItemCreateResponseItemTankSpecShapeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ItemCreateResponseItemTankSpecShapeUnknown, rawValue);
}
