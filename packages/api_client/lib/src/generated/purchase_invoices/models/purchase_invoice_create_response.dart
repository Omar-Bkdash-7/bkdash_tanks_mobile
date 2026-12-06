import 'purchase_invoice_create_response_invoice.dart';

class PurchaseInvoiceCreateResponse {
  const PurchaseInvoiceCreateResponse({required this.invoice});

  factory PurchaseInvoiceCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PurchaseInvoiceCreateResponse(
      invoice: PurchaseInvoiceCreateResponseInvoice.fromJson(
        json["invoice"] as Map<String, Object?>,
      ),
    );
  }

  final PurchaseInvoiceCreateResponseInvoice invoice;

  static const _knownKeys = <String>{"invoice"};

  Map<String, Object?> toJson() => {"invoice": this.invoice.toJson()};
}
