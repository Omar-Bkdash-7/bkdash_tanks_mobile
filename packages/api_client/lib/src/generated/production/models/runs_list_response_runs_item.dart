import 'runs_list_response_runs_item_inventory_status.dart';
import 'runs_list_response_runs_item_materials_item.dart';
import 'runs_list_response_runs_item_outputs_item.dart';
import 'runs_list_response_runs_item_status.dart';

class RunsListResponseRunsItem {
  const RunsListResponseRunsItem({
    required this.runId,
    required this.runNo,
    required this.status,
    required this.inventoryStatus,
    required this.inventoryError,
    required this.equipmentId,
    required this.shift,
    required this.plannedDate,
    required this.businessDate,
    required this.startedAt,
    required this.completedAt,
    required this.salesOrderId,
    required this.materialCostBase,
    required this.extraCostBase,
    required this.totalCostBase,
    required this.note,
    required this.version,
    required this.cancelledAt,
    required this.cancelledBy,
    required this.cancelReason,
    required this.outputs,
    required this.materials,
  });

  factory RunsListResponseRunsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("inventoryError")) {
      throw ArgumentError("Missing required property: inventoryError");
    }
    if (!json.containsKey("equipmentId")) {
      throw ArgumentError("Missing required property: equipmentId");
    }
    if (!json.containsKey("shift")) {
      throw ArgumentError("Missing required property: shift");
    }
    if (!json.containsKey("plannedDate")) {
      throw ArgumentError("Missing required property: plannedDate");
    }
    if (!json.containsKey("businessDate")) {
      throw ArgumentError("Missing required property: businessDate");
    }
    if (!json.containsKey("startedAt")) {
      throw ArgumentError("Missing required property: startedAt");
    }
    if (!json.containsKey("completedAt")) {
      throw ArgumentError("Missing required property: completedAt");
    }
    if (!json.containsKey("salesOrderId")) {
      throw ArgumentError("Missing required property: salesOrderId");
    }
    if (!json.containsKey("materialCostBase")) {
      throw ArgumentError("Missing required property: materialCostBase");
    }
    if (!json.containsKey("totalCostBase")) {
      throw ArgumentError("Missing required property: totalCostBase");
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
    }
    if (!json.containsKey("cancelledAt")) {
      throw ArgumentError("Missing required property: cancelledAt");
    }
    if (!json.containsKey("cancelledBy")) {
      throw ArgumentError("Missing required property: cancelledBy");
    }
    if (!json.containsKey("cancelReason")) {
      throw ArgumentError("Missing required property: cancelReason");
    }
    return RunsListResponseRunsItem(
      runId: json["runId"] as String,
      runNo: json["runNo"] as String,
      status: RunsListResponseRunsItemStatus.fromJson(json["status"]),
      inventoryStatus: RunsListResponseRunsItemInventoryStatus.fromJson(json["inventoryStatus"]),
      inventoryError: json["inventoryError"] as String?,
      equipmentId: json["equipmentId"] as String?,
      shift: json["shift"] as String?,
      plannedDate: json["plannedDate"] as String?,
      businessDate: json["businessDate"] as String?,
      startedAt: json["startedAt"] as String?,
      completedAt: json["completedAt"] as String?,
      salesOrderId: json["salesOrderId"] as String?,
      materialCostBase: json["materialCostBase"] as String?,
      extraCostBase: json["extraCostBase"] as String,
      totalCostBase: json["totalCostBase"] as String?,
      note: json["note"] as String?,
      version: _readJsonInteger(json["version"]),
      cancelledAt: json["cancelledAt"] as String?,
      cancelledBy: json["cancelledBy"] as String?,
      cancelReason: json["cancelReason"] as String?,
      outputs: (json["outputs"] as List<Object?>)
          .map((item) => RunsListResponseRunsItemOutputsItem.fromJson(item as Map<String, Object?>))
          .toList(),
      materials: (json["materials"] as List<Object?>)
          .map(
            (item) => RunsListResponseRunsItemMaterialsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
    );
  }

  final String runId;

  final String runNo;

  final RunsListResponseRunsItemStatus status;

  final RunsListResponseRunsItemInventoryStatus inventoryStatus;

  final String? inventoryError;

  final String? equipmentId;

  final String? shift;

  final String? plannedDate;

  final String? businessDate;

  final String? startedAt;

  final String? completedAt;

  final String? salesOrderId;

  final String? materialCostBase;

  final String extraCostBase;

  final String? totalCostBase;

  final String? note;

  final int version;

  final String? cancelledAt;

  final String? cancelledBy;

  final String? cancelReason;

  final List<RunsListResponseRunsItemOutputsItem> outputs;

  final List<RunsListResponseRunsItemMaterialsItem> materials;

  static const _knownKeys = <String>{
    "runId",
    "runNo",
    "status",
    "inventoryStatus",
    "inventoryError",
    "equipmentId",
    "shift",
    "plannedDate",
    "businessDate",
    "startedAt",
    "completedAt",
    "salesOrderId",
    "materialCostBase",
    "extraCostBase",
    "totalCostBase",
    "note",
    "version",
    "cancelledAt",
    "cancelledBy",
    "cancelReason",
    "outputs",
    "materials",
  };

  Map<String, Object?> toJson() => {
    "runId": this.runId,
    "runNo": this.runNo,
    "status": this.status.toJson(),
    "inventoryStatus": this.inventoryStatus.toJson(),
    "inventoryError": this.inventoryError,
    "equipmentId": this.equipmentId,
    "shift": this.shift,
    "plannedDate": this.plannedDate,
    "businessDate": this.businessDate,
    "startedAt": this.startedAt,
    "completedAt": this.completedAt,
    "salesOrderId": this.salesOrderId,
    "materialCostBase": this.materialCostBase,
    "extraCostBase": this.extraCostBase,
    "totalCostBase": this.totalCostBase,
    "note": this.note,
    "version": this.version,
    "cancelledAt": this.cancelledAt,
    "cancelledBy": this.cancelledBy,
    "cancelReason": this.cancelReason,
    "outputs": this.outputs.map((item) => item.toJson()).toList(),
    "materials": this.materials.map((item) => item.toJson()).toList(),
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
