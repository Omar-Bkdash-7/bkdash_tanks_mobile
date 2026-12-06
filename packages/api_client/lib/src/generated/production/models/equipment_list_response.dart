import 'equipment_list_response_equipment_item.dart';

class EquipmentListResponse {
  const EquipmentListResponse({
    required this.equipment,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory EquipmentListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return EquipmentListResponse(
      equipment: (json["equipment"] as List<Object?>)
          .map((item) => EquipmentListResponseEquipmentItem.fromJson(item as Map<String, Object?>))
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<EquipmentListResponseEquipmentItem> equipment;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"equipment", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "equipment": this.equipment.map((item) => item.toJson()).toList(),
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
