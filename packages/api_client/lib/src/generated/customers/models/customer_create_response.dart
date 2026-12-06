import 'customer_create_response_customer.dart';

class CustomerCreateResponse {
  const CustomerCreateResponse({required this.customer});

  factory CustomerCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CustomerCreateResponse(
      customer: CustomerCreateResponseCustomer.fromJson(json["customer"] as Map<String, Object?>),
    );
  }

  final CustomerCreateResponseCustomer customer;

  static const _knownKeys = <String>{"customer"};

  Map<String, Object?> toJson() => {"customer": this.customer.toJson()};
}
