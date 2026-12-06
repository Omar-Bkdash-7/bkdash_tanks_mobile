import 'run_update_request_materials_item.dart';
import 'run_update_request_outputs_item.dart';

class RunUpdateRequest {
  const RunUpdateRequest({
    this.equipmentId,
    this.shift,
    this.plannedDate,
    this.businessDate,
    this.note,
    this.outputs,
    this.materials,
    this.expectedVersion,
  });

  factory RunUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return RunUpdateRequest(
      equipmentId: json.containsKey("equipmentId") ? json["equipmentId"] as String? : null,
      shift: json.containsKey("shift") ? json["shift"] as String? : null,
      plannedDate: json.containsKey("plannedDate") ? json["plannedDate"] as String? : null,
      businessDate: json.containsKey("businessDate") ? json["businessDate"] as String : null,
      note: json.containsKey("note") ? json["note"] as String? : null,
      outputs: json.containsKey("outputs")
          ? (json["outputs"] as List<Object?>)
                .map((item) => RunUpdateRequestOutputsItem.fromJson(item as Map<String, Object?>))
                .toList()
          : null,
      materials: json.containsKey("materials")
          ? (json["materials"] as List<Object?>)
                .map((item) => RunUpdateRequestMaterialsItem.fromJson(item as Map<String, Object?>))
                .toList()
          : null,
      expectedVersion: json.containsKey("expectedVersion")
          ? _readJsonInteger(json["expectedVersion"])
          : null,
    );
  }

  final String? equipmentId;

  final String? shift;

  final String? plannedDate;

  final String? businessDate;

  final String? note;

  final List<RunUpdateRequestOutputsItem>? outputs;

  final List<RunUpdateRequestMaterialsItem>? materials;

  final int? expectedVersion;

  static const _knownKeys = <String>{
    "equipmentId",
    "shift",
    "plannedDate",
    "businessDate",
    "note",
    "outputs",
    "materials",
    "expectedVersion",
  };

  Map<String, Object?> toJson() => {
    if (this.equipmentId != null) "equipmentId": this.equipmentId,
    if (this.shift != null) "shift": this.shift,
    if (this.plannedDate != null) "plannedDate": this.plannedDate,
    if (this.businessDate != null) "businessDate": this.businessDate,
    if (this.note != null) "note": this.note,
    if (this.outputs != null) "outputs": this.outputs?.map((item) => item.toJson()).toList(),
    if (this.materials != null) "materials": this.materials?.map((item) => item.toJson()).toList(),
    if (this.expectedVersion != null) "expectedVersion": this.expectedVersion,
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
