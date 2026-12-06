import 'boms_list_response_boms_item_lines_item.dart';
import 'boms_list_response_boms_item_status.dart';

class BomsListResponseBomsItem {
  const BomsListResponseBomsItem({
    required this.bomId,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.version,
    required this.status,
    required this.name,
    required this.notes,
    required this.activatedAt,
    required this.activatedBy,
    required this.lines,
  });

  factory BomsListResponseBomsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("name")) {
      throw ArgumentError("Missing required property: name");
    }
    if (!json.containsKey("notes")) {
      throw ArgumentError("Missing required property: notes");
    }
    if (!json.containsKey("activatedAt")) {
      throw ArgumentError("Missing required property: activatedAt");
    }
    if (!json.containsKey("activatedBy")) {
      throw ArgumentError("Missing required property: activatedBy");
    }
    return BomsListResponseBomsItem(
      bomId: json["bomId"] as String,
      itemId: json["itemId"] as String,
      itemSku: json["itemSku"] as String,
      itemName: json["itemName"] as String,
      version: _readJsonInteger(json["version"]),
      status: BomsListResponseBomsItemStatus.fromJson(json["status"]),
      name: json["name"] as String?,
      notes: json["notes"] as String?,
      activatedAt: json["activatedAt"] as String?,
      activatedBy: json["activatedBy"] as String?,
      lines: (json["lines"] as List<Object?>)
          .map((item) => BomsListResponseBomsItemLinesItem.fromJson(item as Map<String, Object?>))
          .toList(),
    );
  }

  final String bomId;

  final String itemId;

  final String itemSku;

  final String itemName;

  final int version;

  final BomsListResponseBomsItemStatus status;

  final String? name;

  final String? notes;

  final String? activatedAt;

  final String? activatedBy;

  final List<BomsListResponseBomsItemLinesItem> lines;

  static const _knownKeys = <String>{
    "bomId",
    "itemId",
    "itemSku",
    "itemName",
    "version",
    "status",
    "name",
    "notes",
    "activatedAt",
    "activatedBy",
    "lines",
  };

  Map<String, Object?> toJson() => {
    "bomId": this.bomId,
    "itemId": this.itemId,
    "itemSku": this.itemSku,
    "itemName": this.itemName,
    "version": this.version,
    "status": this.status.toJson(),
    "name": this.name,
    "notes": this.notes,
    "activatedAt": this.activatedAt,
    "activatedBy": this.activatedBy,
    "lines": this.lines.map((item) => item.toJson()).toList(),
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
