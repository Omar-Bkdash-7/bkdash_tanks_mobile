enum EquipmentCreateRequestStatusValue {
  active("ACTIVE"),
  maintenance("MAINTENANCE"),
  retired("RETIRED");

  const EquipmentCreateRequestStatusValue(this.value);
  final String value;
}

sealed class EquipmentCreateRequestStatus {
  const EquipmentCreateRequestStatus();
  static const active = EquipmentCreateRequestStatusKnown(EquipmentCreateRequestStatusValue.active);
  static const maintenance = EquipmentCreateRequestStatusKnown(
    EquipmentCreateRequestStatusValue.maintenance,
  );
  static const retired = EquipmentCreateRequestStatusKnown(
    EquipmentCreateRequestStatusValue.retired,
  );
  factory EquipmentCreateRequestStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "EquipmentCreateRequestStatus");
    }
    for (final value in EquipmentCreateRequestStatusValue.values) {
      if (value.value == json) return EquipmentCreateRequestStatusKnown(value);
    }
    return EquipmentCreateRequestStatusUnknown(json);
  }
  String toJson();
}

final class EquipmentCreateRequestStatusKnown extends EquipmentCreateRequestStatus {
  const EquipmentCreateRequestStatusKnown(this.value);
  final EquipmentCreateRequestStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is EquipmentCreateRequestStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(EquipmentCreateRequestStatusKnown, value);
}

final class EquipmentCreateRequestStatusUnknown extends EquipmentCreateRequestStatus {
  const EquipmentCreateRequestStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is EquipmentCreateRequestStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(EquipmentCreateRequestStatusUnknown, rawValue);
}
