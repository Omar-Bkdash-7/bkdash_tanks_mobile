class StockAdjustmentsControllerCreateRequestLinesItem {
  const StockAdjustmentsControllerCreateRequestLinesItem({
    required this.itemId,
    this.lineNo,
    this.countedQty,
    this.deltaQty,
    this.unitCostBase,
    this.note,
  });

  factory StockAdjustmentsControllerCreateRequestLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return StockAdjustmentsControllerCreateRequestLinesItem(
      itemId: json["itemId"] as String,
      lineNo: json.containsKey("lineNo") ? _readJsonInteger(json["lineNo"]) : null,
      countedQty: json.containsKey("countedQty") ? json["countedQty"] as String : null,
      deltaQty: json.containsKey("deltaQty") ? json["deltaQty"] as String : null,
      unitCostBase: json.containsKey("unitCostBase") ? json["unitCostBase"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
    );
  }

  final String itemId;

  final int? lineNo;

  final String? countedQty;

  final String? deltaQty;

  final String? unitCostBase;

  final String? note;

  static const _knownKeys = <String>{
    "itemId",
    "lineNo",
    "countedQty",
    "deltaQty",
    "unitCostBase",
    "note",
  };

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    if (this.lineNo != null) "lineNo": this.lineNo,
    if (this.countedQty != null) "countedQty": this.countedQty,
    if (this.deltaQty != null) "deltaQty": this.deltaQty,
    if (this.unitCostBase != null) "unitCostBase": this.unitCostBase,
    if (this.note != null) "note": this.note,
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
