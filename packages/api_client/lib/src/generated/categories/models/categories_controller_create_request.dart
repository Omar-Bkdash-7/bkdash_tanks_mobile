class CategoriesControllerCreateRequest {
  const CategoriesControllerCreateRequest({required this.name, this.nameEn, this.sortOrder});

  factory CategoriesControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CategoriesControllerCreateRequest(
      name: json["name"] as String,
      nameEn: json.containsKey("nameEn") ? json["nameEn"] as String : null,
      sortOrder: json.containsKey("sortOrder") ? _readJsonInteger(json["sortOrder"]) : null,
    );
  }

  final String name;

  final String? nameEn;

  final int? sortOrder;

  static const _knownKeys = <String>{"name", "nameEn", "sortOrder"};

  Map<String, Object?> toJson() => {
    "name": this.name,
    if (this.nameEn != null) "nameEn": this.nameEn,
    if (this.sortOrder != null) "sortOrder": this.sortOrder,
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
