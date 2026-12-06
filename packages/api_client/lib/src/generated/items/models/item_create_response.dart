import 'item_create_response_item.dart';

class ItemCreateResponse {
  const ItemCreateResponse({required this.item});

  factory ItemCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ItemCreateResponse(
      item: ItemCreateResponseItem.fromJson(json["item"] as Map<String, Object?>),
    );
  }

  final ItemCreateResponseItem item;

  static const _knownKeys = <String>{"item"};

  Map<String, Object?> toJson() => {"item": this.item.toJson()};
}
