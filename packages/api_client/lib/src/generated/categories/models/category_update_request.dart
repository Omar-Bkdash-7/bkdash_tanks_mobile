import 'category_update_request_item_type.dart';

class CategoryUpdateRequest {
  const CategoryUpdateRequest({
    this.name,
    this.nameEn,
    this.itemType,
    this.sortOrder,
    this.isActive,
    this.sizes,
    this.imageKey,
  });

  factory CategoryUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CategoryUpdateRequest(
      name: json.containsKey("name") ? json["name"] as String : null,
      nameEn: json.containsKey("nameEn") ? json["nameEn"] as String? : null,
      itemType: json.containsKey("itemType")
          ? CategoryUpdateRequestItemType.fromJson(json["itemType"])
          : null,
      sortOrder: json.containsKey("sortOrder") ? _readJsonInteger(json["sortOrder"]) : null,
      isActive: json.containsKey("isActive") ? json["isActive"] as bool : null,
      sizes: json.containsKey("sizes")
          ? (json["sizes"] as List<Object?>).map((item) => _readJsonInteger(item)).toList()
          : null,
      imageKey: json.containsKey("imageKey") ? json["imageKey"] as String? : null,
    );
  }

  final String? name;

  final String? nameEn;

  final CategoryUpdateRequestItemType? itemType;

  final int? sortOrder;

  final bool? isActive;

  final List<int>? sizes;

  final String? imageKey;

  static const _knownKeys = <String>{
    "name",
    "nameEn",
    "itemType",
    "sortOrder",
    "isActive",
    "sizes",
    "imageKey",
  };

  Map<String, Object?> toJson() => {
    if (this.name != null) "name": this.name,
    if (this.nameEn != null) "nameEn": this.nameEn,
    if (this.itemType != null) "itemType": this.itemType?.toJson(),
    if (this.sortOrder != null) "sortOrder": this.sortOrder,
    if (this.isActive != null) "isActive": this.isActive,
    if (this.sizes != null) "sizes": this.sizes?.map((item) => item).toList(),
    if (this.imageKey != null) "imageKey": this.imageKey,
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
