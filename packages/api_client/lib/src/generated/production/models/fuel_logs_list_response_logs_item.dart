import 'fuel_logs_list_response_logs_item_inventory_status.dart';
import 'fuel_logs_list_response_logs_item_status.dart';

class FuelLogsListResponseLogsItem {
  const FuelLogsListResponseLogsItem({
    required this.usageId,
    required this.equipmentId,
    required this.equipmentCode,
    required this.fuelItemId,
    required this.fuelSku,
    required this.fuelName,
    required this.unitCode,
    required this.quantity,
    required this.businessDate,
    required this.runId,
    required this.hoursRun,
    required this.status,
    required this.inventoryStatus,
    required this.unitCostBase,
    required this.totalCostBase,
    required this.note,
    required this.voidedAt,
    required this.voidedBy,
    required this.voidReason,
  });

  factory FuelLogsListResponseLogsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("equipmentCode")) {
      throw ArgumentError("Missing required property: equipmentCode");
    }
    if (!json.containsKey("runId")) {
      throw ArgumentError("Missing required property: runId");
    }
    if (!json.containsKey("hoursRun")) {
      throw ArgumentError("Missing required property: hoursRun");
    }
    if (!json.containsKey("unitCostBase")) {
      throw ArgumentError("Missing required property: unitCostBase");
    }
    if (!json.containsKey("totalCostBase")) {
      throw ArgumentError("Missing required property: totalCostBase");
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
    }
    if (!json.containsKey("voidedAt")) {
      throw ArgumentError("Missing required property: voidedAt");
    }
    if (!json.containsKey("voidedBy")) {
      throw ArgumentError("Missing required property: voidedBy");
    }
    if (!json.containsKey("voidReason")) {
      throw ArgumentError("Missing required property: voidReason");
    }
    return FuelLogsListResponseLogsItem(
      usageId: json["usageId"] as String,
      equipmentId: json["equipmentId"] as String,
      equipmentCode: json["equipmentCode"] as String?,
      fuelItemId: json["fuelItemId"] as String,
      fuelSku: json["fuelSku"] as String,
      fuelName: json["fuelName"] as String,
      unitCode: json["unitCode"] as String,
      quantity: json["quantity"] as String,
      businessDate: json["businessDate"] as String,
      runId: json["runId"] as String?,
      hoursRun: json["hoursRun"] as String?,
      status: FuelLogsListResponseLogsItemStatus.fromJson(json["status"]),
      inventoryStatus: FuelLogsListResponseLogsItemInventoryStatus.fromJson(
        json["inventoryStatus"],
      ),
      unitCostBase: json["unitCostBase"] as String?,
      totalCostBase: json["totalCostBase"] as String?,
      note: json["note"] as String?,
      voidedAt: json["voidedAt"] as String?,
      voidedBy: json["voidedBy"] as String?,
      voidReason: json["voidReason"] as String?,
    );
  }

  final String usageId;

  final String equipmentId;

  final String? equipmentCode;

  final String fuelItemId;

  final String fuelSku;

  final String fuelName;

  final String unitCode;

  final String quantity;

  final String businessDate;

  final String? runId;

  final String? hoursRun;

  final FuelLogsListResponseLogsItemStatus status;

  final FuelLogsListResponseLogsItemInventoryStatus inventoryStatus;

  final String? unitCostBase;

  final String? totalCostBase;

  final String? note;

  final String? voidedAt;

  final String? voidedBy;

  final String? voidReason;

  static const _knownKeys = <String>{
    "usageId",
    "equipmentId",
    "equipmentCode",
    "fuelItemId",
    "fuelSku",
    "fuelName",
    "unitCode",
    "quantity",
    "businessDate",
    "runId",
    "hoursRun",
    "status",
    "inventoryStatus",
    "unitCostBase",
    "totalCostBase",
    "note",
    "voidedAt",
    "voidedBy",
    "voidReason",
  };

  Map<String, Object?> toJson() => {
    "usageId": this.usageId,
    "equipmentId": this.equipmentId,
    "equipmentCode": this.equipmentCode,
    "fuelItemId": this.fuelItemId,
    "fuelSku": this.fuelSku,
    "fuelName": this.fuelName,
    "unitCode": this.unitCode,
    "quantity": this.quantity,
    "businessDate": this.businessDate,
    "runId": this.runId,
    "hoursRun": this.hoursRun,
    "status": this.status.toJson(),
    "inventoryStatus": this.inventoryStatus.toJson(),
    "unitCostBase": this.unitCostBase,
    "totalCostBase": this.totalCostBase,
    "note": this.note,
    "voidedAt": this.voidedAt,
    "voidedBy": this.voidedBy,
    "voidReason": this.voidReason,
  };
}
