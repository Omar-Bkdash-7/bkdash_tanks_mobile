enum EquipmentCreateResponseEquipmentTypeValue {
  machine("MACHINE"),
  generator("GENERATOR"),
  mold("MOLD"),
  vehicle("VEHICLE"),
  other("OTHER");

  const EquipmentCreateResponseEquipmentTypeValue(this.value);
  final String value;
}

sealed class EquipmentCreateResponseEquipmentType {
  const EquipmentCreateResponseEquipmentType();
  static const machine = EquipmentCreateResponseEquipmentTypeKnown(
    EquipmentCreateResponseEquipmentTypeValue.machine,
  );
  static const generator = EquipmentCreateResponseEquipmentTypeKnown(
    EquipmentCreateResponseEquipmentTypeValue.generator,
  );
  static const mold = EquipmentCreateResponseEquipmentTypeKnown(
    EquipmentCreateResponseEquipmentTypeValue.mold,
  );
  static const vehicle = EquipmentCreateResponseEquipmentTypeKnown(
    EquipmentCreateResponseEquipmentTypeValue.vehicle,
  );
  static const other = EquipmentCreateResponseEquipmentTypeKnown(
    EquipmentCreateResponseEquipmentTypeValue.other,
  );
  factory EquipmentCreateResponseEquipmentType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "EquipmentCreateResponseEquipmentType");
    }
    for (final value in EquipmentCreateResponseEquipmentTypeValue.values) {
      if (value.value == json) return EquipmentCreateResponseEquipmentTypeKnown(value);
    }
    return EquipmentCreateResponseEquipmentTypeUnknown(json);
  }
  String toJson();
}

final class EquipmentCreateResponseEquipmentTypeKnown extends EquipmentCreateResponseEquipmentType {
  const EquipmentCreateResponseEquipmentTypeKnown(this.value);
  final EquipmentCreateResponseEquipmentTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is EquipmentCreateResponseEquipmentTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(EquipmentCreateResponseEquipmentTypeKnown, value);
}

final class EquipmentCreateResponseEquipmentTypeUnknown
    extends EquipmentCreateResponseEquipmentType {
  const EquipmentCreateResponseEquipmentTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is EquipmentCreateResponseEquipmentTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(EquipmentCreateResponseEquipmentTypeUnknown, rawValue);
}
