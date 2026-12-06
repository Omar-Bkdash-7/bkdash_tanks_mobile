import 'sales_payment_create_response_payment.dart';

class SalesPaymentCreateResponse {
  const SalesPaymentCreateResponse({required this.payment});

  factory SalesPaymentCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesPaymentCreateResponse(
      payment: SalesPaymentCreateResponsePayment.fromJson(json["payment"] as Map<String, Object?>),
    );
  }

  final SalesPaymentCreateResponsePayment payment;

  static const _knownKeys = <String>{"payment"};

  Map<String, Object?> toJson() => {"payment": this.payment.toJson()};
}
