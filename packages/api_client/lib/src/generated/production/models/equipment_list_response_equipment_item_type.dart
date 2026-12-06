enum EquipmentListResponseEquipmentItemTypeValue {
  machine("MACHINE"),
  generator("GENERATOR"),
  mold("MOLD"),
  vehicle("VEHICLE"),
  other("OTHER");

  const EquipmentListResponseEquipmentItemTypeValue(this.value);
  final String value;
}

sealed class EquipmentListResponseEquipmentItemType {
  const EquipmentListResponseEquipmentItemType();
  static const machine = EquipmentListResponseEquipmentItemTypeKnown(
    EquipmentListResponseEquipmentItemTypeValue.machine,
  );
  static const generator = EquipmentListResponseEquipmentItemTypeKnown(
    EquipmentListResponseEquipmentItemTypeValue.generator,
  );
  static const mold = EquipmentListResponseEquipmentItemTypeKnown(
    EquipmentListResponseEquipmentItemTypeValue.mold,
  );
  static const vehicle = EquipmentListResponseEquipmentItemTypeKnown(
    EquipmentListResponseEquipmentItemTypeValue.vehicle,
  );
  static const other = EquipmentListResponseEquipmentItemTypeKnown(
    EquipmentListResponseEquipmentItemTypeValue.other,
  );
  factory EquipmentListResponseEquipmentItemType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "EquipmentListResponseEquipmentItemType");
    }
    for (final value in EquipmentListResponseEquipmentItemTypeValue.values) {
      if (value.value == json) return EquipmentListResponseEquipmentItemTypeKnown(value);
    }
    return EquipmentListResponseEquipmentItemTypeUnknown(json);
  }
  String toJson();
}

final class EquipmentListResponseEquipmentItemTypeKnown
    extends EquipmentListResponseEquipmentItemType {
  const EquipmentListResponseEquipmentItemTypeKnown(this.value);
  final EquipmentListResponseEquipmentItemTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is EquipmentListResponseEquipmentItemTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(EquipmentListResponseEquipmentItemTypeKnown, value);
}

final class EquipmentListResponseEquipmentItemTypeUnknown
    extends EquipmentListResponseEquipmentItemType {
  const EquipmentListResponseEquipmentItemTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is EquipmentListResponseEquipmentItemTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(EquipmentListResponseEquipmentItemTypeUnknown, rawValue);
}
