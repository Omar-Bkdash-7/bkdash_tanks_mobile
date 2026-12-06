import 'units_list_response_units_item.dart';

class UnitsListResponse {
  const UnitsListResponse({required this.units});

  factory UnitsListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return UnitsListResponse(
      units: (json["units"] as List<Object?>)
          .map((item) => UnitsListResponseUnitsItem.fromJson(item as Map<String, Object?>))
          .toList(),
    );
  }

  final List<UnitsListResponseUnitsItem> units;

  static const _knownKeys = <String>{"units"};

  Map<String, Object?> toJson() => {"units": this.units.map((item) => item.toJson()).toList()};
}
