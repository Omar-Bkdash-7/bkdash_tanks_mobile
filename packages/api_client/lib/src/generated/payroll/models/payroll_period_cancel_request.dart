class PayrollPeriodCancelRequest {
  const PayrollPeriodCancelRequest({required this.reason});

  factory PayrollPeriodCancelRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollPeriodCancelRequest(reason: json["reason"] as String);
  }

  final String reason;

  static const _knownKeys = <String>{"reason"};

  Map<String, Object?> toJson() => {"reason": this.reason};
}
