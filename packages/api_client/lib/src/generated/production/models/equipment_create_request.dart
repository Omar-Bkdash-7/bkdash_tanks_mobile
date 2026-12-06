import 'equipment_create_request_status.dart';
import 'equipment_create_request_type.dart';

class EquipmentCreateRequest {
  const EquipmentCreateRequest({
    required this.code,
    required this.name,
    required this.type,
    this.status,
    this.defaultFuelItemId,
    this.notes,
  });

  factory EquipmentCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return EquipmentCreateRequest(
      code: json["code"] as String,
      name: json["name"] as String,
      type: EquipmentCreateRequestType.fromJson(json["type"]),
      status: json.containsKey("status")
          ? EquipmentCreateRequestStatus.fromJson(json["status"])
          : null,
      defaultFuelItemId: json.containsKey("defaultFuelItemId")
          ? json["defaultFuelItemId"] as String
          : null,
      notes: json.containsKey("notes") ? json["notes"] as String : null,
    );
  }

  final String code;

  final String name;

  final EquipmentCreateRequestType type;

  final EquipmentCreateRequestStatus? status;

  final String? defaultFuelItemId;

  final String? notes;

  static const _knownKeys = <String>{
    "code",
    "name",
    "type",
    "status",
    "defaultFuelItemId",
    "notes",
  };

  Map<String, Object?> toJson() => {
    "code": this.code,
    "name": this.name,
    "type": this.type.toJson(),
    if (this.status != null) "status": this.status?.toJson(),
    if (this.defaultFuelItemId != null) "defaultFuelItemId": this.defaultFuelItemId,
    if (this.notes != null) "notes": this.notes,
  };
}
