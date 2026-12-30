import 'units_controller_create_response_unit.dart';

class UnitsControllerCreateResponse {
  const UnitsControllerCreateResponse({required this.unit});

  factory UnitsControllerCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return UnitsControllerCreateResponse(
      unit: UnitsControllerCreateResponseUnit.fromJson(json["unit"] as Map<String, Object?>),
    );
  }

  final UnitsControllerCreateResponseUnit unit;

  static const _knownKeys = <String>{"unit"};

  Map<String, Object?> toJson() => {"unit": this.unit.toJson()};
}
