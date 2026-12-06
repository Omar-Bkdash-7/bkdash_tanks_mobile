class CustomerMergeRequest {
  const CustomerMergeRequest({required this.intoCustomerId});

  factory CustomerMergeRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CustomerMergeRequest(intoCustomerId: json["intoCustomerId"] as String);
  }

  final String intoCustomerId;

  static const _knownKeys = <String>{"intoCustomerId"};

  Map<String, Object?> toJson() => {"intoCustomerId": this.intoCustomerId};
}
