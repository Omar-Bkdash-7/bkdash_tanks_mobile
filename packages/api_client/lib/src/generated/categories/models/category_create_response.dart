import 'category_create_response_category.dart';

class CategoryCreateResponse {
  const CategoryCreateResponse({required this.category});

  factory CategoryCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CategoryCreateResponse(
      category: CategoryCreateResponseCategory.fromJson(json["category"] as Map<String, Object?>),
    );
  }

  final CategoryCreateResponseCategory category;

  static const _knownKeys = <String>{"category"};

  Map<String, Object?> toJson() => {"category": this.category.toJson()};
}
