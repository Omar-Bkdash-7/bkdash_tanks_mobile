class DashboardControllerGetResponseStockObjectData {
  const DashboardControllerGetResponseStockObjectData({
    required this.items,
    required this.lowStock,
    required this.valueBase,
    required this.truncated,
  });

  factory DashboardControllerGetResponseStockObjectData.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseStockObjectData(
      items: _readJsonInteger(json["items"]),
      lowStock: _readJsonInteger(json["lowStock"]),
      valueBase: json["valueBase"] as String,
      truncated: json["truncated"] as bool,
    );
  }

  final int items;

  final int lowStock;

  final String valueBase;

  final bool truncated;

  static const _knownKeys = <String>{"items", "lowStock", "valueBase", "truncated"};

  Map<String, Object?> toJson() => {
    "items": this.items,
    "lowStock": this.lowStock,
    "valueBase": this.valueBase,
    "truncated": this.truncated,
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
