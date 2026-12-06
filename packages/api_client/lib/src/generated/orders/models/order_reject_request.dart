class OrderRejectRequest {
  const OrderRejectRequest({required this.reason});

  factory OrderRejectRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return OrderRejectRequest(reason: json["reason"] as String);
  }

  final String reason;

  static const _knownKeys = <String>{"reason"};

  Map<String, Object?> toJson() => {"reason": this.reason};
}
