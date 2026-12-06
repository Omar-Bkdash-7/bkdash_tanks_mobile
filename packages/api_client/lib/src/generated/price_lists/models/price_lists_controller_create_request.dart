import 'price_lists_controller_create_request_items_item.dart';

class PriceListsControllerCreateRequest {
  const PriceListsControllerCreateRequest({
    required this.code,
    required this.name,
    this.isDefault,
    this.isActive,
    this.items,
  });

  factory PriceListsControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PriceListsControllerCreateRequest(
      code: json["code"] as String,
      name: json["name"] as String,
      isDefault: json.containsKey("isDefault") ? json["isDefault"] as bool : null,
      isActive: json.containsKey("isActive") ? json["isActive"] as bool : null,
      items: json.containsKey("items")
          ? (json["items"] as List<Object?>)
                .map(
                  (item) => PriceListsControllerCreateRequestItemsItem.fromJson(
                    item as Map<String, Object?>,
                  ),
                )
                .toList()
          : null,
    );
  }

  final String code;

  final String name;

  final bool? isDefault;

  final bool? isActive;

  final List<PriceListsControllerCreateRequestItemsItem>? items;

  static const _knownKeys = <String>{"code", "name", "isDefault", "isActive", "items"};

  Map<String, Object?> toJson() => {
    "code": this.code,
    "name": this.name,
    if (this.isDefault != null) "isDefault": this.isDefault,
    if (this.isActive != null) "isActive": this.isActive,
    if (this.items != null) "items": this.items?.map((item) => item.toJson()).toList(),
  };
}
