class CategoryDeleteResponse {
  const CategoryDeleteResponse({required this.categoryId});

  factory CategoryDeleteResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CategoryDeleteResponse(categoryId: json["categoryId"] as String);
  }

  final String categoryId;

  static const _knownKeys = <String>{"categoryId"};

  Map<String, Object?> toJson() => {"categoryId": this.categoryId};
}
