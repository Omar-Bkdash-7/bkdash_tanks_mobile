import 'units_controller_create_request_item_types_item.dart';
import 'units_controller_create_request_kind.dart';

class UnitsControllerCreateRequest {
  const UnitsControllerCreateRequest({
    required this.code,
    required this.name,
    this.nameEn,
    required this.kind,
    this.itemTypes,
  });

  factory UnitsControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return UnitsControllerCreateRequest(
      code: json["code"] as String,
      name: json["name"] as String,
      nameEn: json.containsKey("nameEn") ? json["nameEn"] as String : null,
      kind: UnitsControllerCreateRequestKind.fromJson(json["kind"]),
      itemTypes: json.containsKey("itemTypes")
          ? (json["itemTypes"] as List<Object?>)
                .map((item) => UnitsControllerCreateRequestItemTypesItem.fromJson(item))
                .toList()
          : null,
    );
  }

  final String code;

  final String name;

  final String? nameEn;

  final UnitsControllerCreateRequestKind kind;

  final List<UnitsControllerCreateRequestItemTypesItem>? itemTypes;

  static const _knownKeys = <String>{"code", "name", "nameEn", "kind", "itemTypes"};

  Map<String, Object?> toJson() => {
    "code": this.code,
    "name": this.name,
    if (this.nameEn != null) "nameEn": this.nameEn,
    "kind": this.kind.toJson(),
    if (this.itemTypes != null) "itemTypes": this.itemTypes?.map((item) => item.toJson()).toList(),
  };
}
