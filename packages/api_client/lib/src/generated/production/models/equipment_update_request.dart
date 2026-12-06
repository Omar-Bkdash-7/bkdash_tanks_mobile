import 'equipment_update_request_status.dart';
import 'equipment_update_request_type.dart';

class EquipmentUpdateRequest {
  const EquipmentUpdateRequest({
    this.code,
    this.name,
    this.type,
    this.status,
    this.defaultFuelItemId,
    this.notes,
  });

  factory EquipmentUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return EquipmentUpdateRequest(
      code: json.containsKey("code") ? json["code"] as String : null,
      name: json.containsKey("name") ? json["name"] as String : null,
      type: json.containsKey("type") ? EquipmentUpdateRequestType.fromJson(json["type"]) : null,
      status: json.containsKey("status")
          ? EquipmentUpdateRequestStatus.fromJson(json["status"])
          : null,
      defaultFuelItemId: json.containsKey("defaultFuelItemId")
          ? json["defaultFuelItemId"] as String?
          : null,
      notes: json.containsKey("notes") ? json["notes"] as String? : null,
    );
  }

  final String? code;

  final String? name;

  final EquipmentUpdateRequestType? type;

  final EquipmentUpdateRequestStatus? status;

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
    if (this.code != null) "code": this.code,
    if (this.name != null) "name": this.name,
    if (this.type != null) "type": this.type?.toJson(),
    if (this.status != null) "status": this.status?.toJson(),
    if (this.defaultFuelItemId != null) "defaultFuelItemId": this.defaultFuelItemId,
    if (this.notes != null) "notes": this.notes,
  };
}
