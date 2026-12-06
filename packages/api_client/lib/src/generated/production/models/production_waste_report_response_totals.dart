class ProductionWasteReportResponseTotals {
  const ProductionWasteReportResponseTotals({
    required this.plannedQty,
    required this.actualQty,
    required this.wasteQty,
  });

  factory ProductionWasteReportResponseTotals.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ProductionWasteReportResponseTotals(
      plannedQty: json["plannedQty"] as String,
      actualQty: json["actualQty"] as String,
      wasteQty: json["wasteQty"] as String,
    );
  }

  final String plannedQty;

  final String actualQty;

  final String wasteQty;

  static const _knownKeys = <String>{"plannedQty", "actualQty", "wasteQty"};

  Map<String, Object?> toJson() => {
    "plannedQty": this.plannedQty,
    "actualQty": this.actualQty,
    "wasteQty": this.wasteQty,
  };
}
