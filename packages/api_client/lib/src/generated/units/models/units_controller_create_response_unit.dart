import 'units_controller_create_response_unit_item_types_item.dart';
import 'units_controller_create_response_unit_kind.dart';

class UnitsControllerCreateResponseUnit {
  const UnitsControllerCreateResponseUnit({
    required this.code,
    required this.name,
    required this.nameEn,
    required this.kind,
    required this.itemTypes,
  });

  factory UnitsControllerCreateResponseUnit.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("nameEn")) {
      throw ArgumentError("Missing required property: nameEn");
    }
    return UnitsControllerCreateResponseUnit(
      code: json["code"] as String,
      name: json["name"] as String,
      nameEn: json["nameEn"] as String?,
      kind: UnitsControllerCreateResponseUnitKind.fromJson(json["kind"]),
      itemTypes: (json["itemTypes"] as List<Object?>)
          .map((item) => UnitsControllerCreateResponseUnitItemTypesItem.fromJson(item))
          .toList(),
    );
  }

  final String code;

  final String name;

  final String? nameEn;

  final UnitsControllerCreateResponseUnitKind kind;

  final List<UnitsControllerCreateResponseUnitItemTypesItem> itemTypes;

  static const _knownKeys = <String>{"code", "name", "nameEn", "kind", "itemTypes"};

  Map<String, Object?> toJson() => {
    "code": this.code,
    "name": this.name,
    "nameEn": this.nameEn,
    "kind": this.kind.toJson(),
    "itemTypes": this.itemTypes.map((item) => item.toJson()).toList(),
  };
}
