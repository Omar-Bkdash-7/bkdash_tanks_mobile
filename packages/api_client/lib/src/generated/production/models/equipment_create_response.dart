import 'equipment_create_response_equipment.dart';

class EquipmentCreateResponse {
  const EquipmentCreateResponse({required this.equipment});

  factory EquipmentCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return EquipmentCreateResponse(
      equipment: EquipmentCreateResponseEquipment.fromJson(
        json["equipment"] as Map<String, Object?>,
      ),
    );
  }

  final EquipmentCreateResponseEquipment equipment;

  static const _knownKeys = <String>{"equipment"};

  Map<String, Object?> toJson() => {"equipment": this.equipment.toJson()};
}
