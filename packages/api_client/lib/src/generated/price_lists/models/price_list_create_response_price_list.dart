import 'price_list_create_response_price_list_items_item.dart';

class PriceListCreateResponsePriceList {
  const PriceListCreateResponsePriceList({
    required this.priceListId,
    required this.code,
    required this.name,
    required this.isDefault,
    required this.isActive,
    required this.items,
  });

  factory PriceListCreateResponsePriceList.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PriceListCreateResponsePriceList(
      priceListId: json["priceListId"] as String,
      code: json["code"] as String,
      name: json["name"] as String,
      isDefault: json["isDefault"] as bool,
      isActive: json["isActive"] as bool,
      items: (json["items"] as List<Object?>)
          .map(
            (item) =>
                PriceListCreateResponsePriceListItemsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
    );
  }

  final String priceListId;

  final String code;

  final String name;

  final bool isDefault;

  final bool isActive;

  final List<PriceListCreateResponsePriceListItemsItem> items;

  static const _knownKeys = <String>{
    "priceListId",
    "code",
    "name",
    "isDefault",
    "isActive",
    "items",
  };

  Map<String, Object?> toJson() => {
    "priceListId": this.priceListId,
    "code": this.code,
    "name": this.name,
    "isDefault": this.isDefault,
    "isActive": this.isActive,
    "items": this.items.map((item) => item.toJson()).toList(),
  };
}
