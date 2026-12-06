class RunUpdateRequestOutputsItem {
  const RunUpdateRequestOutputsItem({required this.bomId, required this.goodQty, this.rejectQty});

  factory RunUpdateRequestOutputsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return RunUpdateRequestOutputsItem(
      bomId: json["bomId"] as String,
      goodQty: json["goodQty"] as String,
      rejectQty: json.containsKey("rejectQty") ? json["rejectQty"] as String : null,
    );
  }

  final String bomId;

  final String goodQty;

  final String? rejectQty;

  static const _knownKeys = <String>{"bomId", "goodQty", "rejectQty"};

  Map<String, Object?> toJson() => {
    "bomId": this.bomId,
    "goodQty": this.goodQty,
    if (this.rejectQty != null) "rejectQty": this.rejectQty,
  };
}
