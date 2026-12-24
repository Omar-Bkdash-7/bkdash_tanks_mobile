import 'items_controller_list_response_items_item_tank_spec.dart';
import 'items_controller_list_response_items_item_type.dart';

class ItemsControllerListResponseItemsItem {
  const ItemsControllerListResponseItemsItem({
    required this.itemId,
    required this.sku,
    required this.barcode,
    required this.name,
    required this.nameEn,
    required this.type,
    required this.unitCode,
    required this.unitName,
    required this.allowNegative,
    required this.minStockLevel,
    required this.groupCode,
    required this.categoryId,
    this.imageKey,
    this.imageUrl,
    required this.isActive,
    required this.version,
    required this.tankSpec,
  });

  factory ItemsControllerListResponseItemsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("barcode")) {
      throw ArgumentError("Missing required property: barcode");
    }
    if (!json.containsKey("nameEn")) {
      throw ArgumentError("Missing required property: nameEn");
    }
    if (!json.containsKey("minStockLevel")) {
      throw ArgumentError("Missing required property: minStockLevel");
    }
    if (!json.containsKey("groupCode")) {
      throw ArgumentError("Missing required property: groupCode");
    }
    if (!json.containsKey("categoryId")) {
      throw ArgumentError("Missing required property: categoryId");
    }
    if (!json.containsKey("tankSpec")) {
      throw ArgumentError("Missing required property: tankSpec");
    }
    return ItemsControllerListResponseItemsItem(
      itemId: json["itemId"] as String,
      sku: json["sku"] as String,
      barcode: json["barcode"] as String?,
      name: json["name"] as String,
      nameEn: json["nameEn"] as String?,
      type: ItemsControllerListResponseItemsItemType.fromJson(json["type"]),
      unitCode: json["unitCode"] as String,
      unitName: json["unitName"] as String,
      allowNegative: json["allowNegative"] as bool,
      minStockLevel: json["minStockLevel"] as String?,
      groupCode: json["groupCode"] as String?,
      categoryId: json["categoryId"] as String?,
      imageKey: json.containsKey("imageKey") ? json["imageKey"] as String? : null,
      imageUrl: json.containsKey("imageUrl") ? json["imageUrl"] as String? : null,
      isActive: json["isActive"] as bool,
      version: _readJsonInteger(json["version"]),
      tankSpec: json["tankSpec"] == null
          ? null
          : ItemsControllerListResponseItemsItemTankSpec.fromJson(
              json["tankSpec"] as Map<String, Object?>,
            ),
    );
  }

  final String itemId;

  final String sku;

  final String? barcode;

  final String name;

  final String? nameEn;

  final ItemsControllerListResponseItemsItemType type;

  final String unitCode;

  final String unitName;

  final bool allowNegative;

  final String? minStockLevel;

  final String? groupCode;

  final String? categoryId;

  final String? imageKey;

  final String? imageUrl;

  final bool isActive;

  final int version;

  final ItemsControllerListResponseItemsItemTankSpec? tankSpec;

  static const _knownKeys = <String>{
    "itemId",
    "sku",
    "barcode",
    "name",
    "nameEn",
    "type",
    "unitCode",
    "unitName",
    "allowNegative",
    "minStockLevel",
    "groupCode",
    "categoryId",
    "imageKey",
    "imageUrl",
    "isActive",
    "version",
    "tankSpec",
  };

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "sku": this.sku,
    "barcode": this.barcode,
    "name": this.name,
    "nameEn": this.nameEn,
    "type": this.type.toJson(),
    "unitCode": this.unitCode,
    "unitName": this.unitName,
    "allowNegative": this.allowNegative,
    "minStockLevel": this.minStockLevel,
    "groupCode": this.groupCode,
    "categoryId": this.categoryId,
    if (this.imageKey != null) "imageKey": this.imageKey,
    if (this.imageUrl != null) "imageUrl": this.imageUrl,
    "isActive": this.isActive,
    "version": this.version,
    "tankSpec": this.tankSpec?.toJson(),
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
