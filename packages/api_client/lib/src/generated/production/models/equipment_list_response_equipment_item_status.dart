enum EquipmentListResponseEquipmentItemStatusValue {
  active("ACTIVE"),
  maintenance("MAINTENANCE"),
  retired("RETIRED");

  const EquipmentListResponseEquipmentItemStatusValue(this.value);
  final String value;
}

sealed class EquipmentListResponseEquipmentItemStatus {
  const EquipmentListResponseEquipmentItemStatus();
  static const active = EquipmentListResponseEquipmentItemStatusKnown(
    EquipmentListResponseEquipmentItemStatusValue.active,
  );
  static const maintenance = EquipmentListResponseEquipmentItemStatusKnown(
    EquipmentListResponseEquipmentItemStatusValue.maintenance,
  );
  static const retired = EquipmentListResponseEquipmentItemStatusKnown(
    EquipmentListResponseEquipmentItemStatusValue.retired,
  );
  factory EquipmentListResponseEquipmentItemStatus.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "EquipmentListResponseEquipmentItemStatus");
    }
    for (final value in EquipmentListResponseEquipmentItemStatusValue.values) {
      if (value.value == json) return EquipmentListResponseEquipmentItemStatusKnown(value);
    }
    return EquipmentListResponseEquipmentItemStatusUnknown(json);
  }
  String toJson();
}

final class EquipmentListResponseEquipmentItemStatusKnown
    extends EquipmentListResponseEquipmentItemStatus {
  const EquipmentListResponseEquipmentItemStatusKnown(this.value);
  final EquipmentListResponseEquipmentItemStatusValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is EquipmentListResponseEquipmentItemStatusKnown && other.value == value;
  @override
  int get hashCode => Object.hash(EquipmentListResponseEquipmentItemStatusKnown, value);
}

final class EquipmentListResponseEquipmentItemStatusUnknown
    extends EquipmentListResponseEquipmentItemStatus {
  const EquipmentListResponseEquipmentItemStatusUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is EquipmentListResponseEquipmentItemStatusUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(EquipmentListResponseEquipmentItemStatusUnknown, rawValue);
}
