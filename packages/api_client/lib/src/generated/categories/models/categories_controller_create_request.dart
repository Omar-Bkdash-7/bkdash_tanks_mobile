import 'categories_controller_create_request_item_type.dart';

class CategoriesControllerCreateRequest {
  const CategoriesControllerCreateRequest({
    required this.name,
    this.nameEn,
    this.itemType,
    this.sortOrder,
    this.sizes,
    this.imageKey,
  });

  factory CategoriesControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CategoriesControllerCreateRequest(
      name: json["name"] as String,
      nameEn: json.containsKey("nameEn") ? json["nameEn"] as String : null,
      itemType: json.containsKey("itemType")
          ? CategoriesControllerCreateRequestItemType.fromJson(json["itemType"])
          : null,
      sortOrder: json.containsKey("sortOrder") ? _readJsonInteger(json["sortOrder"]) : null,
      sizes: json.containsKey("sizes")
          ? (json["sizes"] as List<Object?>).map((item) => _readJsonInteger(item)).toList()
          : null,
      imageKey: json.containsKey("imageKey") ? json["imageKey"] as String : null,
    );
  }

  final String name;

  final String? nameEn;

  final CategoriesControllerCreateRequestItemType? itemType;

  final int? sortOrder;

  final List<int>? sizes;

  final String? imageKey;

  static const _knownKeys = <String>{
    "name",
    "nameEn",
    "itemType",
    "sortOrder",
    "sizes",
    "imageKey",
  };

  Map<String, Object?> toJson() => {
    "name": this.name,
    if (this.nameEn != null) "nameEn": this.nameEn,
    if (this.itemType != null) "itemType": this.itemType?.toJson(),
    if (this.sortOrder != null) "sortOrder": this.sortOrder,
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
