class ExpenseCategoriesListResponseCategoriesItem {
  const ExpenseCategoriesListResponseCategoriesItem({
    required this.categoryId,
    required this.code,
    required this.name,
    required this.nameEn,
    required this.sortOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ExpenseCategoriesListResponseCategoriesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("nameEn")) {
      throw ArgumentError("Missing required property: nameEn");
    }
    return ExpenseCategoriesListResponseCategoriesItem(
      categoryId: json["categoryId"] as String,
      code: json["code"] as String,
      name: json["name"] as String,
      nameEn: json["nameEn"] as String?,
      sortOrder: _readJsonInteger(json["sortOrder"]),
      isActive: json["isActive"] as bool,
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
      updatedAt: DateTime.parse(json["updatedAt"] as String).toUtc(),
    );
  }

  final String categoryId;

  final String code;

  final String name;

  final String? nameEn;

  final int sortOrder;

  final bool isActive;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const _knownKeys = <String>{
    "categoryId",
    "code",
    "name",
    "nameEn",
    "sortOrder",
    "isActive",
    "createdAt",
    "updatedAt",
  };

  Map<String, Object?> toJson() => {
    "categoryId": this.categoryId,
    "code": this.code,
    "name": this.name,
    "nameEn": this.nameEn,
    "sortOrder": this.sortOrder,
    "isActive": this.isActive,
    "createdAt": this.createdAt.toUtc().toIso8601String(),
    "updatedAt": this.updatedAt.toUtc().toIso8601String(),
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
