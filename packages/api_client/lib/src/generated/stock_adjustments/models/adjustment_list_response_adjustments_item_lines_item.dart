class AdjustmentListResponseAdjustmentsItemLinesItem {
  const AdjustmentListResponseAdjustmentsItemLinesItem({
    required this.lineId,
    required this.itemId,
    required this.lineNo,
    required this.systemQty,
    required this.countedQty,
    required this.deltaQty,
    required this.unitCostBase,
    required this.note,
  });

  factory AdjustmentListResponseAdjustmentsItemLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("countedQty")) {
      throw ArgumentError("Missing required property: countedQty");
    }
    if (!json.containsKey("unitCostBase")) {
      throw ArgumentError("Missing required property: unitCostBase");
    }
    if (!json.containsKey("note")) {
      throw ArgumentError("Missing required property: note");
    }
    return AdjustmentListResponseAdjustmentsItemLinesItem(
      lineId: json["lineId"] as String,
      itemId: json["itemId"] as String,
      lineNo: _readJsonInteger(json["lineNo"]),
      systemQty: json["systemQty"] as String,
      countedQty: json["countedQty"] as String?,
      deltaQty: json["deltaQty"] as String,
      unitCostBase: json["unitCostBase"] as String?,
      note: json["note"] as String?,
    );
  }

  final String lineId;

  final String itemId;

  final int lineNo;

  final String systemQty;

  final String? countedQty;

  final String deltaQty;

  final String? unitCostBase;

  final String? note;

  static const _knownKeys = <String>{
    "lineId",
    "itemId",
    "lineNo",
    "systemQty",
    "countedQty",
    "deltaQty",
    "unitCostBase",
    "note",
  };

  Map<String, Object?> toJson() => {
    "lineId": this.lineId,
    "itemId": this.itemId,
    "lineNo": this.lineNo,
    "systemQty": this.systemQty,
    "countedQty": this.countedQty,
    "deltaQty": this.deltaQty,
    "unitCostBase": this.unitCostBase,
    "note": this.note,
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
