class ProductionFuelReportResponseRowsItem {
  const ProductionFuelReportResponseRowsItem({
    required this.equipmentId,
    required this.equipmentCode,
    required this.equipmentName,
    required this.fuelItemId,
    required this.fuelSku,
    required this.unitCode,
    required this.quantity,
    required this.totalCostBase,
    required this.logs,
  });

  factory ProductionFuelReportResponseRowsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("equipmentCode")) {
      throw ArgumentError("Missing required property: equipmentCode");
    }
    if (!json.containsKey("equipmentName")) {
      throw ArgumentError("Missing required property: equipmentName");
    }
    return ProductionFuelReportResponseRowsItem(
      equipmentId: json["equipmentId"] as String,
      equipmentCode: json["equipmentCode"] as String?,
      equipmentName: json["equipmentName"] as String?,
      fuelItemId: json["fuelItemId"] as String,
      fuelSku: json["fuelSku"] as String,
      unitCode: json["unitCode"] as String,
      quantity: json["quantity"] as String,
      totalCostBase: json["totalCostBase"] as String,
      logs: _readJsonInteger(json["logs"]),
    );
  }

  final String equipmentId;

  final String? equipmentCode;

  final String? equipmentName;

  final String fuelItemId;

  final String fuelSku;

  final String unitCode;

  final String quantity;

  final String totalCostBase;

  final int logs;

  static const _knownKeys = <String>{
    "equipmentId",
    "equipmentCode",
    "equipmentName",
    "fuelItemId",
    "fuelSku",
    "unitCode",
    "quantity",
    "totalCostBase",
    "logs",
  };

  Map<String, Object?> toJson() => {
    "equipmentId": this.equipmentId,
    "equipmentCode": this.equipmentCode,
    "equipmentName": this.equipmentName,
    "fuelItemId": this.fuelItemId,
    "fuelSku": this.fuelSku,
    "unitCode": this.unitCode,
    "quantity": this.quantity,
    "totalCostBase": this.totalCostBase,
    "logs": this.logs,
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
