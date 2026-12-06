import 'customer_merge_response_customer.dart';
import 'customer_merge_response_merged.dart';

class CustomerMergeResponse {
  const CustomerMergeResponse({required this.customer, required this.merged});

  factory CustomerMergeResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CustomerMergeResponse(
      customer: CustomerMergeResponseCustomer.fromJson(json["customer"] as Map<String, Object?>),
      merged: CustomerMergeResponseMerged.fromJson(json["merged"] as Map<String, Object?>),
    );
  }

  final CustomerMergeResponseCustomer customer;

  final CustomerMergeResponseMerged merged;

  static const _knownKeys = <String>{"customer", "merged"};

  Map<String, Object?> toJson() => {
    "customer": this.customer.toJson(),
    "merged": this.merged.toJson(),
  };
}
