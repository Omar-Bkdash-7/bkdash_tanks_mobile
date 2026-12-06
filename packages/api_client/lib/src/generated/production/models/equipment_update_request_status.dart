enum EquipmentUpdateRequestStatusValue {
  active("ACTIVE"),
  maintenance("MAINTENANCE"),
  retired("RETIRED");

  const EquipmentUpdateRequestStatusValue(this.value);
  final String value;
}

sealed class EquipmentUpdateRequestStatus {
  const EquipmentUpdateRequestStatus();
  static const active = EquipmentUpdateRequestStatusKnown(EquipmentUpdateRequestStatusValue.active);
  static const maintenance = EquipmentUpdateRequestStatusKnown(
    EquipmentUpdateRequestStatusValue.maintenance,
  );
  static const retired = EquipmentUpdateRequestStatusKnown(
    EquipmentUpdateRequestStatusValue.retired,
  );
  factory EquipmentUpdateRequestStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "EquipmentUpdateRequestStatus");
    }
    for (final value in EquipmentUpdateRequestStatusValue.values) {
      if (value.value == json) return EquipmentUpdateRequestStatusKnown(value);
    }
    return EquipmentUpdateRequestStatusUnknown(json);
  }
  String toJson();
}

final class EquipmentUpdateRequestStatusKnown extends EquipmentUpdateRequestStatus {
  const EquipmentUpdateRequestStatusKnown(this.value);
  final EquipmentUpdateRequestStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is EquipmentUpdateRequestStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(EquipmentUpdateRequestStatusKnown, value);
}

final class EquipmentUpdateRequestStatusUnknown extends EquipmentUpdateRequestStatus {
  const EquipmentUpdateRequestStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is EquipmentUpdateRequestStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(EquipmentUpdateRequestStatusUnknown, rawValue);
}
