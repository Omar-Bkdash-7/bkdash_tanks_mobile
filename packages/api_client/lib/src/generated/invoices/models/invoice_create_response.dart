import 'invoice_create_response_invoice.dart';

class InvoiceCreateResponse {
  const InvoiceCreateResponse({required this.invoice});

  factory InvoiceCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return InvoiceCreateResponse(
      invoice: InvoiceCreateResponseInvoice.fromJson(json["invoice"] as Map<String, Object?>),
    );
  }

  final InvoiceCreateResponseInvoice invoice;

  static const _knownKeys = <String>{"invoice"};

  Map<String, Object?> toJson() => {"invoice": this.invoice.toJson()};
}
