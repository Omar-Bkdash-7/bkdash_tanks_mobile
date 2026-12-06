import 'price_list_item_upsert_request_items_item.dart';

class PriceListItemUpsertRequest {
  const PriceListItemUpsertRequest({required this.items});

  factory PriceListItemUpsertRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PriceListItemUpsertRequest(
      items: (json["items"] as List<Object?>)
          .map((item) => PriceListItemUpsertRequestItemsItem.fromJson(item as Map<String, Object?>))
          .toList(),
    );
  }

  final List<PriceListItemUpsertRequestItemsItem> items;

  static const _knownKeys = <String>{"items"};

  Map<String, Object?> toJson() => {"items": this.items.map((item) => item.toJson()).toList()};
}
