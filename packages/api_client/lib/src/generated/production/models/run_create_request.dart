import 'run_create_request_materials_item.dart';
import 'run_create_request_outputs_item.dart';

class RunCreateRequest {
  const RunCreateRequest({
    this.equipmentId,
    this.shift,
    this.plannedDate,
    this.businessDate,
    this.salesOrderId,
    this.note,
    required this.outputs,
    this.materials,
  });

  factory RunCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return RunCreateRequest(
      equipmentId: json.containsKey("equipmentId") ? json["equipmentId"] as String : null,
      shift: json.containsKey("shift") ? json["shift"] as String : null,
      plannedDate: json.containsKey("plannedDate") ? json["plannedDate"] as String : null,
      businessDate: json.containsKey("businessDate") ? json["businessDate"] as String : null,
      salesOrderId: json.containsKey("salesOrderId") ? json["salesOrderId"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
      outputs: (json["outputs"] as List<Object?>)
          .map((item) => RunCreateRequestOutputsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      materials: json.containsKey("materials")
          ? (json["materials"] as List<Object?>)
                .map((item) => RunCreateRequestMaterialsItem.fromJson(item as Map<String, Object?>))
                .toList()
          : null,
    );
  }

  final String? equipmentId;

  final String? shift;

  final String? plannedDate;

  final String? businessDate;

  final String? salesOrderId;

  final String? note;

  final List<RunCreateRequestOutputsItem> outputs;

  final List<RunCreateRequestMaterialsItem>? materials;

  static const _knownKeys = <String>{
    "equipmentId",
    "shift",
    "plannedDate",
    "businessDate",
    "salesOrderId",
    "note",
    "outputs",
    "materials",
  };

  Map<String, Object?> toJson() => {
    if (this.equipmentId != null) "equipmentId": this.equipmentId,
    if (this.shift != null) "shift": this.shift,
    if (this.plannedDate != null) "plannedDate": this.plannedDate,
    if (this.businessDate != null) "businessDate": this.businessDate,
    if (this.salesOrderId != null) "salesOrderId": this.salesOrderId,
    if (this.note != null) "note": this.note,
    "outputs": this.outputs.map((item) => item.toJson()).toList(),
    if (this.materials != null) "materials": this.materials?.map((item) => item.toJson()).toList(),
  };
}
