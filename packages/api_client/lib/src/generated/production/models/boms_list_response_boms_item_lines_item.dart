class BomsListResponseBomsItemLinesItem {
  const BomsListResponseBomsItemLinesItem({
    required this.lineId,
    required this.materialItemId,
    required this.materialSku,
    required this.materialName,
    required this.unitCode,
    required this.quantityPerUnit,
    required this.wastePercent,
  });

  factory BomsListResponseBomsItemLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return BomsListResponseBomsItemLinesItem(
      lineId: json["lineId"] as String,
      materialItemId: json["materialItemId"] as String,
      materialSku: json["materialSku"] as String,
      materialName: json["materialName"] as String,
      unitCode: json["unitCode"] as String,
      quantityPerUnit: json["quantityPerUnit"] as String,
      wastePercent: json["wastePercent"] as String,
    );
  }

  final String lineId;

  final String materialItemId;

  final String materialSku;

  final String materialName;

  final String unitCode;

  final String quantityPerUnit;

  final String wastePercent;

  static const _knownKeys = <String>{
    "lineId",
    "materialItemId",
    "materialSku",
    "materialName",
    "unitCode",
    "quantityPerUnit",
    "wastePercent",
  };

  Map<String, Object?> toJson() => {
    "lineId": this.lineId,
    "materialItemId": this.materialItemId,
    "materialSku": this.materialSku,
    "materialName": this.materialName,
    "unitCode": this.unitCode,
    "quantityPerUnit": this.quantityPerUnit,
    "wastePercent": this.wastePercent,
  };
}
