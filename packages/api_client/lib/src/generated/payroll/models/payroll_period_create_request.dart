class PayrollPeriodCreateRequest {
  const PayrollPeriodCreateRequest({
    required this.name,
    required this.startDate,
    required this.endDate,
  });

  factory PayrollPeriodCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollPeriodCreateRequest(
      name: json["name"] as String,
      startDate: json["startDate"] as String,
      endDate: json["endDate"] as String,
    );
  }

  final String name;

  final String startDate;

  final String endDate;

  static const _knownKeys = <String>{"name", "startDate", "endDate"};

  Map<String, Object?> toJson() => {
    "name": this.name,
    "startDate": this.startDate,
    "endDate": this.endDate,
  };
}
