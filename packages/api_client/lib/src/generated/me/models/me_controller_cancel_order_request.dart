class MeControllerCancelOrderRequest {
  const MeControllerCancelOrderRequest({this.reason});

  factory MeControllerCancelOrderRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return MeControllerCancelOrderRequest(
      reason: json.containsKey("reason") ? json["reason"] as String : null,
    );
  }

  final String? reason;

  static const _knownKeys = <String>{"reason"};

  Map<String, Object?> toJson() => {if (this.reason != null) "reason": this.reason};
}
