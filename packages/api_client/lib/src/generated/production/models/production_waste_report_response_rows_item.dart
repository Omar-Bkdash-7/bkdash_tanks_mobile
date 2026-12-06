class ProductionWasteReportResponseRowsItem {
  const ProductionWasteReportResponseRowsItem({
    required this.runId,
    required this.runNo,
    required this.businessDate,
    required this.equipmentId,
    required this.materialItemId,
    required this.materialSku,
    required this.materialName,
    required this.unitCode,
    required this.plannedQty,
    required this.actualQty,
    required this.wasteQty,
    required this.wastePercent,
  });

  factory ProductionWasteReportResponseRowsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("businessDate")) {
      throw ArgumentError("Missing required property: businessDate");
    }
    if (!json.containsKey("equipmentId")) {
      throw ArgumentError("Missing required property: equipmentId");
    }
    if (!json.containsKey("plannedQty")) {
      throw ArgumentError("Missing required property: plannedQty");
    }
    if (!json.containsKey("wasteQty")) {
      throw ArgumentError("Missing required property: wasteQty");
    }
    if (!json.containsKey("wastePercent")) {
      throw ArgumentError("Missing required property: wastePercent");
    }
    return ProductionWasteReportResponseRowsItem(
      runId: json["runId"] as String,
      runNo: json["runNo"] as String,
      businessDate: json["businessDate"] as String?,
      equipmentId: json["equipmentId"] as String?,
      materialItemId: json["materialItemId"] as String,
      materialSku: json["materialSku"] as String,
      materialName: json["materialName"] as String,
      unitCode: json["unitCode"] as String,
      plannedQty: json["plannedQty"] as String?,
      actualQty: json["actualQty"] as String,
      wasteQty: json["wasteQty"] as String?,
      wastePercent: json["wastePercent"] as String?,
    );
  }

  final String runId;

  final String runNo;

  final String? businessDate;

  final String? equipmentId;

  final String materialItemId;

  final String materialSku;

  final String materialName;

  final String unitCode;

  final String? plannedQty;

  final String actualQty;

  final String? wasteQty;

  final String? wastePercent;

  static const _knownKeys = <String>{
    "runId",
    "runNo",
    "businessDate",
    "equipmentId",
    "materialItemId",
    "materialSku",
    "materialName",
    "unitCode",
    "plannedQty",
    "actualQty",
    "wasteQty",
    "wastePercent",
  };

  Map<String, Object?> toJson() => {
    "runId": this.runId,
    "runNo": this.runNo,
    "businessDate": this.businessDate,
    "equipmentId": this.equipmentId,
    "materialItemId": this.materialItemId,
    "materialSku": this.materialSku,
    "materialName": this.materialName,
    "unitCode": this.unitCode,
    "plannedQty": this.plannedQty,
    "actualQty": this.actualQty,
    "wasteQty": this.wasteQty,
    "wastePercent": this.wastePercent,
  };
}
