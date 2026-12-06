enum EquipmentCreateResponseEquipmentStatusValue {
  active("ACTIVE"),
  maintenance("MAINTENANCE"),
  retired("RETIRED");

  const EquipmentCreateResponseEquipmentStatusValue(this.value);
  final String value;
}

sealed class EquipmentCreateResponseEquipmentStatus {
  const EquipmentCreateResponseEquipmentStatus();
  static const active = EquipmentCreateResponseEquipmentStatusKnown(
    EquipmentCreateResponseEquipmentStatusValue.active,
  );
  static const maintenance = EquipmentCreateResponseEquipmentStatusKnown(
    EquipmentCreateResponseEquipmentStatusValue.maintenance,
  );
  static const retired = EquipmentCreateResponseEquipmentStatusKnown(
    EquipmentCreateResponseEquipmentStatusValue.retired,
  );
  factory EquipmentCreateResponseEquipmentStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "EquipmentCreateResponseEquipmentStatus");
    }
    for (final value in EquipmentCreateResponseEquipmentStatusValue.values) {
      if (value.value == json) return EquipmentCreateResponseEquipmentStatusKnown(value);
    }
    return EquipmentCreateResponseEquipmentStatusUnknown(json);
  }
  String toJson();
}

final class EquipmentCreateResponseEquipmentStatusKnown
    extends EquipmentCreateResponseEquipmentStatus {
  const EquipmentCreateResponseEquipmentStatusKnown(this.value);
  final EquipmentCreateResponseEquipmentStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is EquipmentCreateResponseEquipmentStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(EquipmentCreateResponseEquipmentStatusKnown, value);
}

final class EquipmentCreateResponseEquipmentStatusUnknown
    extends EquipmentCreateResponseEquipmentStatus {
  const EquipmentCreateResponseEquipmentStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is EquipmentCreateResponseEquipmentStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(EquipmentCreateResponseEquipmentStatusUnknown, rawValue);
}
