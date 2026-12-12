/// The counter sale of `POST /v1/payments/cash-sale` (design/03).
library;

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

import 'invoice.dart';
import 'payment.dart';

/// One counter line: an item, its quantity and the optional manual price.
///
/// The server prices the line from the customer's list when [unitPrice] is
/// absent. The cash-sale form sends a price only when the user typed one and
/// holds `sales:override-price`.
final class CashSaleLine {
  const CashSaleLine({
    required this.itemId,
    required this.quantity,
    this.unitPrice,
    this.discountAmount,
  });

  final String itemId;
  final Quantity quantity;
  final UnitPrice? unitPrice;
  final String? discountAmount;

  Map<String, Object?> toJson() => <String, Object?>{
    'itemId': itemId,
    'quantity': quantity.toApiString(),
    'unitPrice': ?unitPrice?.toApiString(),
    'discountAmount': ?discountAmount,
  };
}

/// The `POST /v1/payments/cash-sale` body: an invoice and its settlement in
/// one atomic write.
final class CashSaleDraft {
  const CashSaleDraft({
    required this.customerId,
    required this.currency,
    required this.lines,
    required this.tenderCurrency,
    required this.tenderAmount,
    this.customerName,
    this.customerPhone,
    this.fxRate,
    this.invoiceDate,
    this.dueDate,
    this.note,
    this.tenderFxRate,
    this.method = PaymentMethod.cash,
    this.accountId,
    this.reference,
    this.paymentNote,
  });

  final String customerId;
  final String? customerName;
  final String? customerPhone;
  final String currency;
  final String? fxRate;
  final BusinessDate? invoiceDate;
  final BusinessDate? dueDate;
  final String? note;
  final List<CashSaleLine> lines;
  final String tenderCurrency;
  final String tenderAmount;
  final String? tenderFxRate;
  final PaymentMethod method;
  final String? accountId;
  final String? reference;
  final String? paymentNote;

  Map<String, Object?> toJson() => <String, Object?>{
    'customerId': customerId,
    'customerName': ?customerName,
    'customerPhone': ?customerPhone,
    'currency': currency,
    'fxRate': ?fxRate,
    'invoiceDate': ?invoiceDate?.iso8601,
    'dueDate': ?dueDate?.iso8601,
    'note': ?note,
    'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
    'tenderCurrency': tenderCurrency,
    'tenderAmount': tenderAmount,
    'tenderFxRate': ?tenderFxRate,
    'method': method.wireName,
    'accountId': ?accountId,
    'reference': ?reference,
    'paymentNote': ?paymentNote,
  };
}

/// The invoice and the receipt one counter sale posted.
final class CashSaleResult {
  const CashSaleResult({required this.invoice, required this.payment, this.deviationWarning});

  final Invoice invoice;
  final Payment payment;
  final String? deviationWarning;
}
