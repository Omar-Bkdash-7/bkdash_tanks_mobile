enum ItemsControllerCreateRequestTankSpecShapeValue {
  verticalCylinder("VERTICAL_CYLINDER"),
  horizontalCylinder("HORIZONTAL_CYLINDER"),
  rectangular("RECTANGULAR"),
  conical("CONICAL"),
  other("OTHER");

  const ItemsControllerCreateRequestTankSpecShapeValue(this.value);
  final String value;
}

sealed class ItemsControllerCreateRequestTankSpecShape {
  const ItemsControllerCreateRequestTankSpecShape();
  static const verticalCylinder = ItemsControllerCreateRequestTankSpecShapeKnown(
    ItemsControllerCreateRequestTankSpecShapeValue.verticalCylinder,
  );
  static const horizontalCylinder = ItemsControllerCreateRequestTankSpecShapeKnown(
    ItemsControllerCreateRequestTankSpecShapeValue.horizontalCylinder,
  );
  static const rectangular = ItemsControllerCreateRequestTankSpecShapeKnown(
    ItemsControllerCreateRequestTankSpecShapeValue.rectangular,
  );
  static const conical = ItemsControllerCreateRequestTankSpecShapeKnown(
    ItemsControllerCreateRequestTankSpecShapeValue.conical,
  );
  static const other = ItemsControllerCreateRequestTankSpecShapeKnown(
    ItemsControllerCreateRequestTankSpecShapeValue.other,
  );
  factory ItemsControllerCreateRequestTankSpecShape.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ItemsControllerCreateRequestTankSpecShape");
    }
    for (final value in ItemsControllerCreateRequestTankSpecShapeValue.values) {
      if (value.value == json) return ItemsControllerCreateRequestTankSpecShapeKnown(value);
    }
    return ItemsControllerCreateRequestTankSpecShapeUnknown(json);
  }
  String toJson();
}

final class ItemsControllerCreateRequestTankSpecShapeKnown
    extends ItemsControllerCreateRequestTankSpecShape {
  const ItemsControllerCreateRequestTankSpecShapeKnown(this.value);
  final ItemsControllerCreateRequestTankSpecShapeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerCreateRequestTankSpecShapeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ItemsControllerCreateRequestTankSpecShapeKnown, value);
}

final class ItemsControllerCreateRequestTankSpecShapeUnknown
    extends ItemsControllerCreateRequestTankSpecShape {
  const ItemsControllerCreateRequestTankSpecShapeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerCreateRequestTankSpecShapeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ItemsControllerCreateRequestTankSpecShapeUnknown, rawValue);
}
