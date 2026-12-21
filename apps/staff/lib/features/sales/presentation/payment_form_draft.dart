import 'package:bkdash_core/bkdash_core.dart';

import '../domain/payment.dart';

/// The localized validation messages the payment form shows.
final class PaymentFormMessages {
  const PaymentFormMessages({
    required this.amountInvalid,
    required this.rateInvalid,
    required this.noInvoices,
  });

  final String amountInvalid;
  final String rateInvalid;
  final String noInvoices;
}

/// A validation failure of the payment form's own checks.
final class PaymentFormException implements Exception {
  const PaymentFormException(this.message);

  final String message;
}

/// Validates the typed payment fields and builds the `POST /v1/payments`
/// draft, or throws the first localized failure the form would show.
///
/// Manual allocations are sent only while [manualAllocation] is on, and only
/// for invoices with a typed amount; an empty manual list is a refusal rather
/// than silently falling back to the server's automatic allocation.
PaymentDraft buildPaymentDraft({
  required String customerId,
  required BusinessDate date,
  required String tenderCurrency,
  required String settleCurrency,
  required String tenderAmount,
  required String settleAmount,
  required String fxRate,
  required PaymentMethod method,
  required String reference,
  required String note,
  required bool manualAllocation,
  required Iterable<String> invoiceIds,
  required String Function(String invoiceId) allocationAmount,
  required PaymentFormMessages messages,
}) {
  final String tender = tenderAmount.trim();
  if (!PaymentRules.amount.hasMatch(tender)) throw PaymentFormException(messages.amountInvalid);

  final String typedSettle = settleAmount.trim();
  if (typedSettle.isNotEmpty && !PaymentRules.amount.hasMatch(typedSettle)) {
    throw PaymentFormException(messages.amountInvalid);
  }
  final String rate = fxRate.trim();
  if (rate.isNotEmpty && !PaymentRules.rate.hasMatch(rate)) {
    throw PaymentFormException(messages.rateInvalid);
  }

  List<AllocationInput>? allocations;
  if (manualAllocation) {
    allocations = <AllocationInput>[];
    for (final String invoiceId in invoiceIds) {
      final String raw = allocationAmount(invoiceId).trim();
      if (raw.isEmpty) continue;
      if (!PaymentRules.amount.hasMatch(raw)) {
        throw PaymentFormException(messages.amountInvalid);
      }
      allocations.add(AllocationInput(invoiceId: invoiceId, amount: raw));
    }
    if (allocations.isEmpty) throw PaymentFormException(messages.noInvoices);
  }

  return PaymentDraft(
    customerId: customerId,
    paymentDate: date,
    tenderCurrency: tenderCurrency,
    tenderAmount: tender,
    fxRate: rate.isEmpty ? null : rate,
    settleCurrency: settleCurrency,
    settleAmount: typedSettle.isEmpty ? null : typedSettle,
    method: method,
    reference: _optional(reference),
    note: _optional(note),
    allocations: allocations,
  );
}

String? _optional(String raw) {
  final String value = raw.trim();
  return value.isEmpty ? null : value;
}
