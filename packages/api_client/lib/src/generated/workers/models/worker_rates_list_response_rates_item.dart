class WorkerRatesListResponseRatesItem {
  const WorkerRatesListResponseRatesItem({
    required this.rateId,
    required this.workerId,
    required this.rate,
    required this.currency,
    required this.effectiveFrom,
    required this.effectiveTo,
    required this.createdBy,
    required this.createdAt,
  });

  factory WorkerRatesListResponseRatesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("effectiveTo")) {
      throw ArgumentError("Missing required property: effectiveTo");
    }
    if (!json.containsKey("createdBy")) {
      throw ArgumentError("Missing required property: createdBy");
    }
    return WorkerRatesListResponseRatesItem(
      rateId: json["rateId"] as String,
      workerId: json["workerId"] as String,
      rate: json["rate"] as String,
      currency: json["currency"] as String,
      effectiveFrom: json["effectiveFrom"] as String,
      effectiveTo: json["effectiveTo"] as String?,
      createdBy: json["createdBy"] as String?,
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
    );
  }

  final String rateId;

  final String workerId;

  final String rate;

  final String currency;

  final String effectiveFrom;

  final String? effectiveTo;

  final String? createdBy;

  final DateTime createdAt;

  static const _knownKeys = <String>{
    "rateId",
    "workerId",
    "rate",
    "currency",
    "effectiveFrom",
    "effectiveTo",
    "createdBy",
    "createdAt",
  };

  Map<String, Object?> toJson() => {
    "rateId": this.rateId,
    "workerId": this.workerId,
    "rate": this.rate,
    "currency": this.currency,
    "effectiveFrom": this.effectiveFrom,
    "effectiveTo": this.effectiveTo,
    "createdBy": this.createdBy,
    "createdAt": this.createdAt.toUtc().toIso8601String(),
  };
}
