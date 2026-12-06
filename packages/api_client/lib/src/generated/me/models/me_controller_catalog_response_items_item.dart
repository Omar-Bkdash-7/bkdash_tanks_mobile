import 'me_controller_catalog_response_items_item_availability.dart';
import 'me_controller_catalog_response_items_item_tiers_item.dart';

class MeControllerCatalogResponseItemsItem {
  const MeControllerCatalogResponseItemsItem({
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.currency,
    required this.unitPrice,
    required this.tiers,
    required this.availability,
  });

  factory MeControllerCatalogResponseItemsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("availability")) {
      throw ArgumentError("Missing required property: availability");
    }
    return MeControllerCatalogResponseItemsItem(
      itemId: json["itemId"] as String,
      itemSku: json["itemSku"] as String,
      itemName: json["itemName"] as String,
      currency: json["currency"] as String,
      unitPrice: json["unitPrice"] as String,
      tiers: (json["tiers"] as List<Object?>)
          .map(
            (item) => MeControllerCatalogResponseItemsItemTiersItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
      availability: json["availability"] == null
          ? null
          : MeControllerCatalogResponseItemsItemAvailability.fromJson(
              json["availability"] as Map<String, Object?>,
            ),
    );
  }

  final String itemId;

  final String itemSku;

  final String itemName;

  final String currency;

  final String unitPrice;

  final List<MeControllerCatalogResponseItemsItemTiersItem> tiers;

  final MeControllerCatalogResponseItemsItemAvailability? availability;

  static const _knownKeys = <String>{
    "itemId",
    "itemSku",
    "itemName",
    "currency",
    "unitPrice",
    "tiers",
    "availability",
  };

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "itemSku": this.itemSku,
    "itemName": this.itemName,
    "currency": this.currency,
    "unitPrice": this.unitPrice,
    "tiers": this.tiers.map((item) => item.toJson()).toList(),
    "availability": this.availability?.toJson(),
  };
}
