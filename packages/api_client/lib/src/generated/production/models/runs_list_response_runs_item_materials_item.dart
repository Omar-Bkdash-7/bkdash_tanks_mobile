class RunsListResponseRunsItemMaterialsItem {
  const RunsListResponseRunsItemMaterialsItem({
    required this.lineId,
    required this.materialItemId,
    required this.materialSku,
    required this.materialName,
    required this.unitCode,
    required this.plannedQty,
    required this.actualQty,
    required this.unitCostBase,
    required this.totalCostBase,
  });

  factory RunsListResponseRunsItemMaterialsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("plannedQty")) {
      throw ArgumentError("Missing required property: plannedQty");
    }
    if (!json.containsKey("unitCostBase")) {
      throw ArgumentError("Missing required property: unitCostBase");
    }
    if (!json.containsKey("totalCostBase")) {
      throw ArgumentError("Missing required property: totalCostBase");
    }
    return RunsListResponseRunsItemMaterialsItem(
      lineId: json["lineId"] as String,
      materialItemId: json["materialItemId"] as String,
      materialSku: json["materialSku"] as String,
      materialName: json["materialName"] as String,
      unitCode: json["unitCode"] as String,
      plannedQty: json["plannedQty"] as String?,
      actualQty: json["actualQty"] as String,
      unitCostBase: json["unitCostBase"] as String?,
      totalCostBase: json["totalCostBase"] as String?,
    );
  }

  final String lineId;

  final String materialItemId;

  final String materialSku;

  final String materialName;

  final String unitCode;

  final String? plannedQty;

  final String actualQty;

  final String? unitCostBase;

  final String? totalCostBase;

  static const _knownKeys = <String>{
    "lineId",
    "materialItemId",
    "materialSku",
    "materialName",
    "unitCode",
    "plannedQty",
    "actualQty",
    "unitCostBase",
    "totalCostBase",
  };

  Map<String, Object?> toJson() => {
    "lineId": this.lineId,
    "materialItemId": this.materialItemId,
    "materialSku": this.materialSku,
    "materialName": this.materialName,
    "unitCode": this.unitCode,
    "plannedQty": this.plannedQty,
    "actualQty": this.actualQty,
    "unitCostBase": this.unitCostBase,
    "totalCostBase": this.totalCostBase,
  };
}
