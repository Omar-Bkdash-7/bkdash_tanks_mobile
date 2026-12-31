import 'categories_controller_update_response_category_item_type.dart';

class CategoriesControllerUpdateResponseCategory {
  const CategoriesControllerUpdateResponseCategory({
    required this.categoryId,
    required this.name,
    required this.nameEn,
    this.itemType,
    required this.sortOrder,
    required this.isActive,
    this.sizes,
    this.imageKey,
    this.imageUrl,
  });

  factory CategoriesControllerUpdateResponseCategory.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("nameEn")) {
      throw ArgumentError("Missing required property: nameEn");
    }
    return CategoriesControllerUpdateResponseCategory(
      categoryId: json["categoryId"] as String,
      name: json["name"] as String,
      nameEn: json["nameEn"] as String?,
      itemType: json.containsKey("itemType")
          ? CategoriesControllerUpdateResponseCategoryItemType.fromJson(json["itemType"])
          : null,
      sortOrder: _readJsonInteger(json["sortOrder"]),
      isActive: json["isActive"] as bool,
      sizes: json.containsKey("sizes")
          ? (json["sizes"] as List<Object?>).map((item) => _readJsonInteger(item)).toList()
          : null,
      imageKey: json.containsKey("imageKey") ? json["imageKey"] as String? : null,
      imageUrl: json.containsKey("imageUrl") ? json["imageUrl"] as String? : null,
    );
  }

  final String categoryId;

  final String name;

  final String? nameEn;

  final CategoriesControllerUpdateResponseCategoryItemType? itemType;

  final int sortOrder;

  final bool isActive;

  final List<int>? sizes;

  final String? imageKey;

  final String? imageUrl;

  static const _knownKeys = <String>{
    "categoryId",
    "name",
    "nameEn",
    "itemType",
    "sortOrder",
    "isActive",
    "sizes",
    "imageKey",
    "imageUrl",
  };

  Map<String, Object?> toJson() => {
    "categoryId": this.categoryId,
    "name": this.name,
    "nameEn": this.nameEn,
    if (this.itemType != null) "itemType": this.itemType?.toJson(),
    "sortOrder": this.sortOrder,
    "isActive": this.isActive,
    if (this.sizes != null) "sizes": this.sizes?.map((item) => item).toList(),
    if (this.imageKey != null) "imageKey": this.imageKey,
    if (this.imageUrl != null) "imageUrl": this.imageUrl,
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
