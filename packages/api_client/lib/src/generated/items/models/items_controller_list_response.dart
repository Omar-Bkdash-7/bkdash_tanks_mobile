import 'items_controller_list_response_items_item.dart';

class ItemsControllerListResponse {
  const ItemsControllerListResponse({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
    this.additionalProperties = const {},
  });

  factory ItemsControllerListResponse.fromJson(Map<String, Object?> json) =>
      ItemsControllerListResponse(
        items: (json["items"] as List<Object?>)
            .map(
              (item) => ItemsControllerListResponseItemsItem.fromJson(item as Map<String, Object?>),
            )
            .toList(),
        total: _readJsonInteger(json["total"]),
        limit: _readJsonInteger(json["limit"]),
        offset: _readJsonInteger(json["offset"]),
        additionalProperties: {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        },
      );

  final List<ItemsControllerListResponseItemsItem> items;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"items", "total", "limit", "offset"};

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "items": this.items.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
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
