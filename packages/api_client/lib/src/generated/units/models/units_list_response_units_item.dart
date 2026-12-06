class UnitsListResponseUnitsItem {
  const UnitsListResponseUnitsItem({required this.code, required this.name, required this.nameEn});

  factory UnitsListResponseUnitsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("nameEn")) {
      throw ArgumentError("Missing required property: nameEn");
    }
    return UnitsListResponseUnitsItem(
      code: json["code"] as String,
      name: json["name"] as String,
      nameEn: json["nameEn"] as String?,
    );
  }

  final String code;

  final String name;

  final String? nameEn;

  static const _knownKeys = <String>{"code", "name", "nameEn"};

  Map<String, Object?> toJson() => {"code": this.code, "name": this.name, "nameEn": this.nameEn};
}
