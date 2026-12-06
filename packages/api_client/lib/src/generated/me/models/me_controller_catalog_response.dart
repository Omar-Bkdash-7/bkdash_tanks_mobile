import 'me_controller_catalog_response_items_item.dart';

class MeControllerCatalogResponse {
  const MeControllerCatalogResponse({
    required this.customerId,
    required this.priceListId,
    required this.priceListCode,
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory MeControllerCatalogResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("priceListId")) {
      throw ArgumentError("Missing required property: priceListId");
    }
    if (!json.containsKey("priceListCode")) {
      throw ArgumentError("Missing required property: priceListCode");
    }
    return MeControllerCatalogResponse(
      customerId: json["customerId"] as String,
      priceListId: json["priceListId"] as String?,
      priceListCode: json["priceListCode"] as String?,
      items: (json["items"] as List<Object?>)
          .map(
            (item) => MeControllerCatalogResponseItemsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final String customerId;

  final String? priceListId;

  final String? priceListCode;

  final List<MeControllerCatalogResponseItemsItem> items;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{
    "customerId",
    "priceListId",
    "priceListCode",
    "items",
    "total",
    "limit",
    "offset",
  };

  Map<String, Object?> toJson() => {
    "customerId": this.customerId,
    "priceListId": this.priceListId,
    "priceListCode": this.priceListCode,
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
