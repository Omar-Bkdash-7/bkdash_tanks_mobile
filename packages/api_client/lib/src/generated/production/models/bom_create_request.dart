import 'bom_create_request_lines_item.dart';

class BomCreateRequest {
  const BomCreateRequest({required this.itemId, this.name, this.notes, required this.lines});

  factory BomCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return BomCreateRequest(
      itemId: json["itemId"] as String,
      name: json.containsKey("name") ? json["name"] as String : null,
      notes: json.containsKey("notes") ? json["notes"] as String : null,
      lines: (json["lines"] as List<Object?>)
          .map((item) => BomCreateRequestLinesItem.fromJson(item as Map<String, Object?>))
          .toList(),
    );
  }

  final String itemId;

  final String? name;

  final String? notes;

  final List<BomCreateRequestLinesItem> lines;

  static const _knownKeys = <String>{"itemId", "name", "notes", "lines"};

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    if (this.name != null) "name": this.name,
    if (this.notes != null) "notes": this.notes,
    "lines": this.lines.map((item) => item.toJson()).toList(),
  };
}
