enum EquipmentCreateRequestTypeValue {
  machine("MACHINE"),
  generator("GENERATOR"),
  mold("MOLD"),
  vehicle("VEHICLE"),
  other("OTHER");

  const EquipmentCreateRequestTypeValue(this.value);
  final String value;
}

sealed class EquipmentCreateRequestType {
  const EquipmentCreateRequestType();
  static const machine = EquipmentCreateRequestTypeKnown(EquipmentCreateRequestTypeValue.machine);
  static const generator = EquipmentCreateRequestTypeKnown(
    EquipmentCreateRequestTypeValue.generator,
  );
  static const mold = EquipmentCreateRequestTypeKnown(EquipmentCreateRequestTypeValue.mold);
  static const vehicle = EquipmentCreateRequestTypeKnown(EquipmentCreateRequestTypeValue.vehicle);
  static const other = EquipmentCreateRequestTypeKnown(EquipmentCreateRequestTypeValue.other);
  factory EquipmentCreateRequestType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "EquipmentCreateRequestType");
    }
    for (final value in EquipmentCreateRequestTypeValue.values) {
      if (value.value == json) return EquipmentCreateRequestTypeKnown(value);
    }
    return EquipmentCreateRequestTypeUnknown(json);
  }
  String toJson();
}

final class EquipmentCreateRequestTypeKnown extends EquipmentCreateRequestType {
  const EquipmentCreateRequestTypeKnown(this.value);
  final EquipmentCreateRequestTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is EquipmentCreateRequestTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(EquipmentCreateRequestTypeKnown, value);
}

final class EquipmentCreateRequestTypeUnknown extends EquipmentCreateRequestType {
  const EquipmentCreateRequestTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is EquipmentCreateRequestTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(EquipmentCreateRequestTypeUnknown, rawValue);
}
