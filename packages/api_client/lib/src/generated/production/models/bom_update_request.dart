import 'bom_update_request_lines_item.dart';

class BomUpdateRequest {
  const BomUpdateRequest({this.name, this.notes, this.lines});

  factory BomUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return BomUpdateRequest(
      name: json.containsKey("name") ? json["name"] as String? : null,
      notes: json.containsKey("notes") ? json["notes"] as String? : null,
      lines: json.containsKey("lines")
          ? (json["lines"] as List<Object?>)
                .map((item) => BomUpdateRequestLinesItem.fromJson(item as Map<String, Object?>))
                .toList()
          : null,
    );
  }

  final String? name;

  final String? notes;

  final List<BomUpdateRequestLinesItem>? lines;

  static const _knownKeys = <String>{"name", "notes", "lines"};

  Map<String, Object?> toJson() => {
    if (this.name != null) "name": this.name,
    if (this.notes != null) "notes": this.notes,
    if (this.lines != null) "lines": this.lines?.map((item) => item.toJson()).toList(),
  };
}
