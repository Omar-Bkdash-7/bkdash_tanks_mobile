class ProductionFuelReportResponseTotals {
  const ProductionFuelReportResponseTotals({required this.quantity, required this.totalCostBase});

  factory ProductionFuelReportResponseTotals.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ProductionFuelReportResponseTotals(
      quantity: json["quantity"] as String,
      totalCostBase: json["totalCostBase"] as String,
    );
  }

  final String quantity;

  final String totalCostBase;

  static const _knownKeys = <String>{"quantity", "totalCostBase"};

  Map<String, Object?> toJson() => {"quantity": this.quantity, "totalCostBase": this.totalCostBase};
}
