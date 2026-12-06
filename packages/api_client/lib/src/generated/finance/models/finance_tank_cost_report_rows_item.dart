class FinanceTankCostReportRowsItem {
  const FinanceTankCostReportRowsItem({
    required this.itemId,
    required this.goodUnits,
    required this.materialsBase,
    required this.fuelBase,
    required this.wagesBase,
    required this.totalBase,
    required this.unitCostBase,
  });

  factory FinanceTankCostReportRowsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceTankCostReportRowsItem(
      itemId: json["itemId"] as String,
      goodUnits: json["goodUnits"] as String,
      materialsBase: json["materialsBase"] as String,
      fuelBase: json["fuelBase"] as String,
      wagesBase: json["wagesBase"] as String,
      totalBase: json["totalBase"] as String,
      unitCostBase: json["unitCostBase"] as String,
    );
  }

  final String itemId;

  final String goodUnits;

  final String materialsBase;

  final String fuelBase;

  final String wagesBase;

  final String totalBase;

  final String unitCostBase;

  static const _knownKeys = <String>{
    "itemId",
    "goodUnits",
    "materialsBase",
    "fuelBase",
    "wagesBase",
    "totalBase",
    "unitCostBase",
  };

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "goodUnits": this.goodUnits,
    "materialsBase": this.materialsBase,
    "fuelBase": this.fuelBase,
    "wagesBase": this.wagesBase,
    "totalBase": this.totalBase,
    "unitCostBase": this.unitCostBase,
  };
}
