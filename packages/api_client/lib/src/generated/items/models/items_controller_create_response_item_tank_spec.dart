import 'items_controller_create_response_item_tank_spec_shape.dart';

class ItemsControllerCreateResponseItemTankSpec {
  const ItemsControllerCreateResponseItemTankSpec({
    required this.capacityLiters,
    required this.shape,
    required this.color,
    this.layers,
    this.heightMm,
    this.diameterMm,
    this.lengthMm,
    this.widthMm,
    this.weightKg,
    this.warrantyMonths,
    required this.itemId,
  });

  factory ItemsControllerCreateResponseItemTankSpec.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ItemsControllerCreateResponseItemTankSpec(
      capacityLiters: _readJsonInteger(json["capacityLiters"]),
      shape: ItemsControllerCreateResponseItemTankSpecShape.fromJson(json["shape"]),
      color: json["color"] as String,
      layers: json.containsKey("layers") ? _readJsonInteger(json["layers"]) : null,
      heightMm: json.containsKey("heightMm") ? _readJsonInteger(json["heightMm"]) : null,
      diameterMm: json.containsKey("diameterMm") ? _readJsonInteger(json["diameterMm"]) : null,
      lengthMm: json.containsKey("lengthMm") ? _readJsonInteger(json["lengthMm"]) : null,
      widthMm: json.containsKey("widthMm") ? _readJsonInteger(json["widthMm"]) : null,
      weightKg: json.containsKey("weightKg") ? json["weightKg"] as String : null,
      warrantyMonths: json.containsKey("warrantyMonths")
          ? _readJsonInteger(json["warrantyMonths"])
          : null,
      itemId: json["itemId"] as String,
    );
  }

  final int capacityLiters;

  final ItemsControllerCreateResponseItemTankSpecShape shape;

  final String color;

  final int? layers;

  final int? heightMm;

  final int? diameterMm;

  final int? lengthMm;

  final int? widthMm;

  final String? weightKg;

  final int? warrantyMonths;

  final String itemId;

  static const _knownKeys = <String>{
    "capacityLiters",
    "shape",
    "color",
    "layers",
    "heightMm",
    "diameterMm",
    "lengthMm",
    "widthMm",
    "weightKg",
    "warrantyMonths",
    "itemId",
  };

  Map<String, Object?> toJson() => {
    "capacityLiters": this.capacityLiters,
    "shape": this.shape.toJson(),
    "color": this.color,
    if (this.layers != null) "layers": this.layers,
    if (this.heightMm != null) "heightMm": this.heightMm,
    if (this.diameterMm != null) "diameterMm": this.diameterMm,
    if (this.lengthMm != null) "lengthMm": this.lengthMm,
    if (this.widthMm != null) "widthMm": this.widthMm,
    if (this.weightKg != null) "weightKg": this.weightKg,
    if (this.warrantyMonths != null) "warrantyMonths": this.warrantyMonths,
    "itemId": this.itemId,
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
