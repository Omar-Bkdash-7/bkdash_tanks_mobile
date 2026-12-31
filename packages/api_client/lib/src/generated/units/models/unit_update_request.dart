import 'unit_update_request_item_types_item.dart';
import 'unit_update_request_kind.dart';

class UnitUpdateRequest {
  const UnitUpdateRequest({this.name, this.nameEn, this.kind, this.itemTypes});

  factory UnitUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return UnitUpdateRequest(
      name: json.containsKey("name") ? json["name"] as String : null,
      nameEn: json.containsKey("nameEn") ? json["nameEn"] as String? : null,
      kind: json.containsKey("kind") ? UnitUpdateRequestKind.fromJson(json["kind"]) : null,
      itemTypes: json.containsKey("itemTypes")
          ? (json["itemTypes"] as List<Object?>)
                .map((item) => UnitUpdateRequestItemTypesItem.fromJson(item))
                .toList()
          : null,
    );
  }

  final String? name;

  final String? nameEn;

  final UnitUpdateRequestKind? kind;

  final List<UnitUpdateRequestItemTypesItem>? itemTypes;

  static const _knownKeys = <String>{"name", "nameEn", "kind", "itemTypes"};

  Map<String, Object?> toJson() => {
    if (this.name != null) "name": this.name,
    if (this.nameEn != null) "nameEn": this.nameEn,
    if (this.kind != null) "kind": this.kind?.toJson(),
    if (this.itemTypes != null) "itemTypes": this.itemTypes?.map((item) => item.toJson()).toList(),
  };
}
