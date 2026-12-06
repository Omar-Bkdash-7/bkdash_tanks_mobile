import 'items_controller_create_request_tank_spec.dart';
import 'items_controller_create_request_type.dart';

class ItemsControllerCreateRequest {
  const ItemsControllerCreateRequest({
    required this.sku,
    this.barcode,
    required this.type,
    required this.name,
    this.nameEn,
    this.description,
    this.categoryId,
    required this.unitCode,
    this.groupCode,
    this.minStockLevel,
    this.allowNegative,
    this.imageKey,
    this.tankSpec,
  });

  factory ItemsControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ItemsControllerCreateRequest(
      sku: json["sku"] as String,
      barcode: json.containsKey("barcode") ? json["barcode"] as String : null,
      type: ItemsControllerCreateRequestType.fromJson(json["type"]),
      name: json["name"] as String,
      nameEn: json.containsKey("nameEn") ? json["nameEn"] as String : null,
      description: json.containsKey("description") ? json["description"] as String : null,
      categoryId: json.containsKey("categoryId") ? json["categoryId"] as String : null,
      unitCode: json["unitCode"] as String,
      groupCode: json.containsKey("groupCode") ? json["groupCode"] as String : null,
      minStockLevel: json.containsKey("minStockLevel") ? json["minStockLevel"] as String : null,
      allowNegative: json.containsKey("allowNegative") ? json["allowNegative"] as bool : null,
      imageKey: json.containsKey("imageKey") ? json["imageKey"] as String : null,
      tankSpec: json.containsKey("tankSpec")
          ? ItemsControllerCreateRequestTankSpec.fromJson(json["tankSpec"] as Map<String, Object?>)
          : null,
    );
  }

  final String sku;

  final String? barcode;

  final ItemsControllerCreateRequestType type;

  final String name;

  final String? nameEn;

  final String? description;

  final String? categoryId;

  final String unitCode;

  final String? groupCode;

  final String? minStockLevel;

  final bool? allowNegative;

  final String? imageKey;

  final ItemsControllerCreateRequestTankSpec? tankSpec;

  static const _knownKeys = <String>{
    "sku",
    "barcode",
    "type",
    "name",
    "nameEn",
    "description",
    "categoryId",
    "unitCode",
    "groupCode",
    "minStockLevel",
    "allowNegative",
    "imageKey",
    "tankSpec",
  };

  Map<String, Object?> toJson() => {
    "sku": this.sku,
    if (this.barcode != null) "barcode": this.barcode,
    "type": this.type.toJson(),
    "name": this.name,
    if (this.nameEn != null) "nameEn": this.nameEn,
    if (this.description != null) "description": this.description,
    if (this.categoryId != null) "categoryId": this.categoryId,
    "unitCode": this.unitCode,
    if (this.groupCode != null) "groupCode": this.groupCode,
    if (this.minStockLevel != null) "minStockLevel": this.minStockLevel,
    if (this.allowNegative != null) "allowNegative": this.allowNegative,
    if (this.imageKey != null) "imageKey": this.imageKey,
    if (this.tankSpec != null) "tankSpec": this.tankSpec?.toJson(),
  };
}
