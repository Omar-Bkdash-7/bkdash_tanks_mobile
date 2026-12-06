import 'equipment_list_response_equipment_item_status.dart';
import 'equipment_list_response_equipment_item_type.dart';

class EquipmentListResponseEquipmentItem {
  const EquipmentListResponseEquipmentItem({
    required this.equipmentId,
    required this.code,
    required this.name,
    required this.type,
    required this.status,
    required this.defaultFuelItemId,
    required this.notes,
  });

  factory EquipmentListResponseEquipmentItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("defaultFuelItemId")) {
      throw ArgumentError("Missing required property: defaultFuelItemId");
    }
    if (!json.containsKey("notes")) {
      throw ArgumentError("Missing required property: notes");
    }
    return EquipmentListResponseEquipmentItem(
      equipmentId: json["equipmentId"] as String,
      code: json["code"] as String,
      name: json["name"] as String,
      type: EquipmentListResponseEquipmentItemType.fromJson(json["type"]),
      status: EquipmentListResponseEquipmentItemStatus.fromJson(json["status"]),
      defaultFuelItemId: json["defaultFuelItemId"] as String?,
      notes: json["notes"] as String?,
    );
  }

  final String equipmentId;

  final String code;

  final String name;

  final EquipmentListResponseEquipmentItemType type;

  final EquipmentListResponseEquipmentItemStatus status;

  final String? defaultFuelItemId;

  final String? notes;

  static const _knownKeys = <String>{
    "equipmentId",
    "code",
    "name",
    "type",
    "status",
    "defaultFuelItemId",
    "notes",
  };

  Map<String, Object?> toJson() => {
    "equipmentId": this.equipmentId,
    "code": this.code,
    "name": this.name,
    "type": this.type.toJson(),
    "status": this.status.toJson(),
    "defaultFuelItemId": this.defaultFuelItemId,
    "notes": this.notes,
  };
}
