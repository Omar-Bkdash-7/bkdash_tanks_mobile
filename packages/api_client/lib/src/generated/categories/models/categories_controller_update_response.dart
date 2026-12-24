import 'categories_controller_update_response_category.dart';

class CategoriesControllerUpdateResponse {
  const CategoriesControllerUpdateResponse({required this.category});

  factory CategoriesControllerUpdateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CategoriesControllerUpdateResponse(
      category: CategoriesControllerUpdateResponseCategory.fromJson(
        json["category"] as Map<String, Object?>,
      ),
    );
  }

  final CategoriesControllerUpdateResponseCategory category;

  static const _knownKeys = <String>{"category"};

  Map<String, Object?> toJson() => {"category": this.category.toJson()};
}
