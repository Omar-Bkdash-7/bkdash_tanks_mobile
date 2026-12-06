class FinanceTankCostReportTotals {
  const FinanceTankCostReportTotals({
    required this.goodUnits,
    required this.materialsBase,
    required this.fuelBase,
    required this.wagesBase,
    required this.totalBase,
  });

  factory FinanceTankCostReportTotals.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceTankCostReportTotals(
      goodUnits: json["goodUnits"] as String,
      materialsBase: json["materialsBase"] as String,
      fuelBase: json["fuelBase"] as String,
      wagesBase: json["wagesBase"] as String,
      totalBase: json["totalBase"] as String,
    );
  }

  final String goodUnits;

  final String materialsBase;

  final String fuelBase;

  final String wagesBase;

  final String totalBase;

  static const _knownKeys = <String>{
    "goodUnits",
    "materialsBase",
    "fuelBase",
    "wagesBase",
    "totalBase",
  };

  Map<String, Object?> toJson() => {
    "goodUnits": this.goodUnits,
    "materialsBase": this.materialsBase,
    "fuelBase": this.fuelBase,
    "wagesBase": this.wagesBase,
    "totalBase": this.totalBase,
  };
}
