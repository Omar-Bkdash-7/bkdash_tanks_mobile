class DashboardControllerGetResponseTodaySalesObjectData {
  const DashboardControllerGetResponseTodaySalesObjectData({required this.revenueBase});

  factory DashboardControllerGetResponseTodaySalesObjectData.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseTodaySalesObjectData(
      revenueBase: json["revenueBase"] as String,
    );
  }

  final String revenueBase;

  static const _knownKeys = <String>{"revenueBase"};

  Map<String, Object?> toJson() => {"revenueBase": this.revenueBase};
}
