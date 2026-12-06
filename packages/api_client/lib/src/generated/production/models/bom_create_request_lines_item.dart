class BomCreateRequestLinesItem {
  const BomCreateRequestLinesItem({
    required this.materialItemId,
    required this.quantityPerUnit,
    this.wastePercent,
  });

  factory BomCreateRequestLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return BomCreateRequestLinesItem(
      materialItemId: json["materialItemId"] as String,
      quantityPerUnit: json["quantityPerUnit"] as String,
      wastePercent: json.containsKey("wastePercent") ? json["wastePercent"] as String : null,
    );
  }

  final String materialItemId;

  final String quantityPerUnit;

  final String? wastePercent;

  static const _knownKeys = <String>{"materialItemId", "quantityPerUnit", "wastePercent"};

  Map<String, Object?> toJson() => {
    "materialItemId": this.materialItemId,
    "quantityPerUnit": this.quantityPerUnit,
    if (this.wastePercent != null) "wastePercent": this.wastePercent,
  };
}
