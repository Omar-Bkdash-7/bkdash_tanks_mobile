class ProductionOutputReportResponseRowsItem {
  const ProductionOutputReportResponseRowsItem({
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.unitCode,
    required this.goodQty,
    required this.rejectQty,
    required this.runs,
    required this.totalCostBase,
  });

  factory ProductionOutputReportResponseRowsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ProductionOutputReportResponseRowsItem(
      itemId: json["itemId"] as String,
      itemSku: json["itemSku"] as String,
      itemName: json["itemName"] as String,
      unitCode: json["unitCode"] as String,
      goodQty: json["goodQty"] as String,
      rejectQty: json["rejectQty"] as String,
      runs: _readJsonInteger(json["runs"]),
      totalCostBase: json["totalCostBase"] as String,
    );
  }

  final String itemId;

  final String itemSku;

  final String itemName;

  final String unitCode;

  final String goodQty;

  final String rejectQty;

  final int runs;

  final String totalCostBase;

  static const _knownKeys = <String>{
    "itemId",
    "itemSku",
    "itemName",
    "unitCode",
    "goodQty",
    "rejectQty",
    "runs",
    "totalCostBase",
  };

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "itemSku": this.itemSku,
    "itemName": this.itemName,
    "unitCode": this.unitCode,
    "goodQty": this.goodQty,
    "rejectQty": this.rejectQty,
    "runs": this.runs,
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
