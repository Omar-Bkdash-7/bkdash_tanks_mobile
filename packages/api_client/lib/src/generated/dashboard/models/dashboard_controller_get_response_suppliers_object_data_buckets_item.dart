class DashboardControllerGetResponseSuppliersObjectDataBucketsItem {
  const DashboardControllerGetResponseSuppliersObjectDataBucketsItem({
    required this.bucket,
    required this.outstanding,
  });

  factory DashboardControllerGetResponseSuppliersObjectDataBucketsItem.fromJson(
    Map<String, Object?> json,
  ) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return DashboardControllerGetResponseSuppliersObjectDataBucketsItem(
      bucket: json["bucket"] as String,
      outstanding: json["outstanding"] as String,
    );
  }

  final String bucket;

  final String outstanding;

  static const _knownKeys = <String>{"bucket", "outstanding"};

  Map<String, Object?> toJson() => {"bucket": this.bucket, "outstanding": this.outstanding};
}
