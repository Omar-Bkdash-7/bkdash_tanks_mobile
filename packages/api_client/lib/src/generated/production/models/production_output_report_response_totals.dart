class ProductionOutputReportResponseTotals {
  const ProductionOutputReportResponseTotals({required this.goodQty, required this.rejectQty});

  factory ProductionOutputReportResponseTotals.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ProductionOutputReportResponseTotals(
      goodQty: json["goodQty"] as String,
      rejectQty: json["rejectQty"] as String,
    );
  }

  final String goodQty;

  final String rejectQty;

  static const _knownKeys = <String>{"goodQty", "rejectQty"};

  Map<String, Object?> toJson() => {"goodQty": this.goodQty, "rejectQty": this.rejectQty};
}
