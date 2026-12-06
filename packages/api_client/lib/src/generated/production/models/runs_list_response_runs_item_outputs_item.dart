class RunsListResponseRunsItemOutputsItem {
  const RunsListResponseRunsItemOutputsItem({
    required this.lineId,
    required this.lineNo,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.unitCode,
    required this.bomId,
    required this.goodQty,
    required this.rejectQty,
    required this.allocationWeight,
    required this.unitCostBase,
    required this.totalCostBase,
  });

  factory RunsListResponseRunsItemOutputsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("bomId")) {
      throw ArgumentError("Missing required property: bomId");
    }
    if (!json.containsKey("allocationWeight")) {
      throw ArgumentError("Missing required property: allocationWeight");
    }
    if (!json.containsKey("unitCostBase")) {
      throw ArgumentError("Missing required property: unitCostBase");
    }
    if (!json.containsKey("totalCostBase")) {
      throw ArgumentError("Missing required property: totalCostBase");
    }
    return RunsListResponseRunsItemOutputsItem(
      lineId: json["lineId"] as String,
      lineNo: _readJsonInteger(json["lineNo"]),
      itemId: json["itemId"] as String,
      itemSku: json["itemSku"] as String,
      itemName: json["itemName"] as String,
      unitCode: json["unitCode"] as String,
      bomId: json["bomId"] as String?,
      goodQty: json["goodQty"] as String,
      rejectQty: json["rejectQty"] as String,
      allocationWeight: json["allocationWeight"] as String?,
      unitCostBase: json["unitCostBase"] as String?,
      totalCostBase: json["totalCostBase"] as String?,
    );
  }

  final String lineId;

  final int lineNo;

  final String itemId;

  final String itemSku;

  final String itemName;

  final String unitCode;

  final String? bomId;

  final String goodQty;

  final String rejectQty;

  final String? allocationWeight;

  final String? unitCostBase;

  final String? totalCostBase;

  static const _knownKeys = <String>{
    "lineId",
    "lineNo",
    "itemId",
    "itemSku",
    "itemName",
    "unitCode",
    "bomId",
    "goodQty",
    "rejectQty",
    "allocationWeight",
    "unitCostBase",
    "totalCostBase",
  };

  Map<String, Object?> toJson() => {
    "lineId": this.lineId,
    "lineNo": this.lineNo,
    "itemId": this.itemId,
    "itemSku": this.itemSku,
    "itemName": this.itemName,
    "unitCode": this.unitCode,
    "bomId": this.bomId,
    "goodQty": this.goodQty,
    "rejectQty": this.rejectQty,
    "allocationWeight": this.allocationWeight,
    "unitCostBase": this.unitCostBase,
    "totalCostBase": this.totalCostBase,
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
