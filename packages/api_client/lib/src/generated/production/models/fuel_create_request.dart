class FuelCreateRequest {
  const FuelCreateRequest({
    required this.equipmentId,
    required this.fuelItemId,
    required this.quantity,
    required this.businessDate,
    this.runId,
    this.hoursRun,
    this.note,
  });

  factory FuelCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FuelCreateRequest(
      equipmentId: json["equipmentId"] as String,
      fuelItemId: json["fuelItemId"] as String,
      quantity: json["quantity"] as String,
      businessDate: json["businessDate"] as String,
      runId: json.containsKey("runId") ? json["runId"] as String : null,
      hoursRun: json.containsKey("hoursRun") ? json["hoursRun"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
    );
  }

  final String equipmentId;

  final String fuelItemId;

  final String quantity;

  final String businessDate;

  final String? runId;

  final String? hoursRun;

  final String? note;

  static const _knownKeys = <String>{
    "equipmentId",
    "fuelItemId",
    "quantity",
    "businessDate",
    "runId",
    "hoursRun",
    "note",
  };

  Map<String, Object?> toJson() => {
    "equipmentId": this.equipmentId,
    "fuelItemId": this.fuelItemId,
    "quantity": this.quantity,
    "businessDate": this.businessDate,
    if (this.runId != null) "runId": this.runId,
    if (this.hoursRun != null) "hoursRun": this.hoursRun,
    if (this.note != null) "note": this.note,
  };
}
