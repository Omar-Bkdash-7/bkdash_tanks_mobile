enum EquipmentUpdateRequestTypeValue {
  machine("MACHINE"),
  generator("GENERATOR"),
  mold("MOLD"),
  vehicle("VEHICLE"),
  other("OTHER");

  const EquipmentUpdateRequestTypeValue(this.value);
  final String value;
}

sealed class EquipmentUpdateRequestType {
  const EquipmentUpdateRequestType();
  static const machine = EquipmentUpdateRequestTypeKnown(EquipmentUpdateRequestTypeValue.machine);
  static const generator = EquipmentUpdateRequestTypeKnown(
    EquipmentUpdateRequestTypeValue.generator,
  );
  static const mold = EquipmentUpdateRequestTypeKnown(EquipmentUpdateRequestTypeValue.mold);
  static const vehicle = EquipmentUpdateRequestTypeKnown(EquipmentUpdateRequestTypeValue.vehicle);
  static const other = EquipmentUpdateRequestTypeKnown(EquipmentUpdateRequestTypeValue.other);
  factory EquipmentUpdateRequestType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "EquipmentUpdateRequestType");
    }
    for (final value in EquipmentUpdateRequestTypeValue.values) {
      if (value.value == json) return EquipmentUpdateRequestTypeKnown(value);
    }
    return EquipmentUpdateRequestTypeUnknown(json);
  }
  String toJson();
}

final class EquipmentUpdateRequestTypeKnown extends EquipmentUpdateRequestType {
  const EquipmentUpdateRequestTypeKnown(this.value);
  final EquipmentUpdateRequestTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is EquipmentUpdateRequestTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(EquipmentUpdateRequestTypeKnown, value);
}

final class EquipmentUpdateRequestTypeUnknown extends EquipmentUpdateRequestType {
  const EquipmentUpdateRequestTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is EquipmentUpdateRequestTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(EquipmentUpdateRequestTypeUnknown, rawValue);
}
