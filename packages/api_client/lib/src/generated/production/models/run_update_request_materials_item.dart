class RunUpdateRequestMaterialsItem {
  const RunUpdateRequestMaterialsItem({required this.materialItemId, required this.actualQty});

  factory RunUpdateRequestMaterialsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return RunUpdateRequestMaterialsItem(
      materialItemId: json["materialItemId"] as String,
      actualQty: json["actualQty"] as String,
    );
  }

  final String materialItemId;

  final String actualQty;

  static const _knownKeys = <String>{"materialItemId", "actualQty"};

  Map<String, Object?> toJson() => {
    "materialItemId": this.materialItemId,
    "actualQty": this.actualQty,
  };
}
