class DashboardControllerGetResponseCustomersObjectData {
  const DashboardControllerGetResponseCustomersObjectData({
    required this.totalExposureBase,
    required this.customers,
    required this.overLimit,
    required this.fxRate,
  });

  factory DashboardControllerGetResponseCustomersObjectData.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("fxRate")) {
      throw ArgumentError("Missing required property: fxRate");
    }
    return DashboardControllerGetResponseCustomersObjectData(
      totalExposureBase: json["totalExposureBase"] as String,
      customers: _readJsonInteger(json["customers"]),
      overLimit: _readJsonInteger(json["overLimit"]),
      fxRate: json["fxRate"] as String?,
    );
  }

  final String totalExposureBase;

  final int customers;

  final int overLimit;

  final String? fxRate;

  static const _knownKeys = <String>{"totalExposureBase", "customers", "overLimit", "fxRate"};

  Map<String, Object?> toJson() => {
    "totalExposureBase": this.totalExposureBase,
    "customers": this.customers,
    "overLimit": this.overLimit,
    "fxRate": this.fxRate,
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
