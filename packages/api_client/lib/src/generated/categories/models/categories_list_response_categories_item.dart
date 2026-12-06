class CategoriesListResponseCategoriesItem {
  const CategoriesListResponseCategoriesItem({
    required this.categoryId,
    required this.name,
    required this.nameEn,
    required this.sortOrder,
    required this.isActive,
  });

  factory CategoriesListResponseCategoriesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("nameEn")) {
      throw ArgumentError("Missing required property: nameEn");
    }
    return CategoriesListResponseCategoriesItem(
      categoryId: json["categoryId"] as String,
      name: json["name"] as String,
      nameEn: json["nameEn"] as String?,
      sortOrder: _readJsonInteger(json["sortOrder"]),
      isActive: json["isActive"] as bool,
    );
  }

  final String categoryId;

  final String name;

  final String? nameEn;

  final int sortOrder;

  final bool isActive;

  static const _knownKeys = <String>{"categoryId", "name", "nameEn", "sortOrder", "isActive"};

  Map<String, Object?> toJson() => {
    "categoryId": this.categoryId,
    "name": this.name,
    "nameEn": this.nameEn,
    "sortOrder": this.sortOrder,
    "isActive": this.isActive,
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
