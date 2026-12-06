import 'cash_sale_create_response_invoice.dart';
import 'cash_sale_create_response_payment.dart';

class CashSaleCreateResponse {
  const CashSaleCreateResponse({required this.invoice, required this.payment});

  factory CashSaleCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CashSaleCreateResponse(
      invoice: CashSaleCreateResponseInvoice.fromJson(json["invoice"] as Map<String, Object?>),
      payment: CashSaleCreateResponsePayment.fromJson(json["payment"] as Map<String, Object?>),
    );
  }

  final CashSaleCreateResponseInvoice invoice;

  final CashSaleCreateResponsePayment payment;

  static const _knownKeys = <String>{"invoice", "payment"};

  Map<String, Object?> toJson() => {
    "invoice": this.invoice.toJson(),
    "payment": this.payment.toJson(),
  };
}
