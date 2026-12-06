import 'supplier_payment_create_response_payment.dart';

class SupplierPaymentCreateResponse {
  const SupplierPaymentCreateResponse({required this.payment});

  factory SupplierPaymentCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SupplierPaymentCreateResponse(
      payment: SupplierPaymentCreateResponsePayment.fromJson(
        json["payment"] as Map<String, Object?>,
      ),
    );
  }

  final SupplierPaymentCreateResponsePayment payment;

  static const _knownKeys = <String>{"payment"};

  Map<String, Object?> toJson() => {"payment": this.payment.toJson()};
}
