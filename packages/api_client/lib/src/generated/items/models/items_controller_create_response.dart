import 'items_controller_create_response_item.dart';

class ItemsControllerCreateResponse {
  const ItemsControllerCreateResponse({required this.item});

  factory ItemsControllerCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ItemsControllerCreateResponse(
      item: ItemsControllerCreateResponseItem.fromJson(json["item"] as Map<String, Object?>),
    );
  }

  final ItemsControllerCreateResponseItem item;

  static const _knownKeys = <String>{"item"};

  Map<String, Object?> toJson() => {"item": this.item.toJson()};
}
