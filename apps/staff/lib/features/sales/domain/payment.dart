/// A customer receipt as `GET /v1/payments` and its detail route send it
/// (design/03).
library;

import 'package:bkdash_core/bkdash_core.dart';

/// The two states of the contract; a voided receipt keeps its number and its
/// reversing entry.
enum PaymentStatus {
  confirmed('CONFIRMED'),
  voided('VOIDED');

  const PaymentStatus(this.wireName);

  final String wireName;

  static PaymentStatus parse(Object? value) {
    for (final status in PaymentStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown payment status: $value');
  }
}

/// How the money reached the shop; the contract's three methods.
enum PaymentMethod {
  cash('CASH'),
  bankTransfer('BANK_TRANSFER'),
  other('OTHER');

  const PaymentMethod(this.wireName);

  final String wireName;

  static PaymentMethod parse(Object? value) {
    for (final method in PaymentMethod.values) {
      if (method.wireName == value) return method;
    }
    throw FormatException('unknown payment method: $value');
  }
}

/// One invoice a receipt settled, as the server allocated it.
final class PaymentAllocation {
  const PaymentAllocation({
    required this.allocationId,
    required this.invoiceId,
    required this.invoiceNo,
    required this.amount,
  });

  factory PaymentAllocation.fromJson(Map<String, Object?> json) => PaymentAllocation(
    allocationId: _string(json, 'allocationId'),
    invoiceId: _string(json, 'invoiceId'),
    invoiceNo: _string(json, 'invoiceNo'),
    amount: _string(json, 'amount'),
  );

  final String allocationId;
  final String invoiceId;
  final String invoiceNo;
  final String amount;
}

/// One receipt with its allocations.
///
/// The money is kept in the server's strings, never in a `double`: [tender]
/// is what the customer handed over, [settle] is the amount applied to the
/// account, and [baseAmount] is the settle amount in the deployment's base
/// currency.
final class Payment {
  const Payment({
    required this.paymentId,
    required this.receiptNo,
    required this.customerId,
    required this.status,
    required this.paymentDate,
    required this.tenderCurrency,
    required this.tenderAmount,
    required this.fxRate,
    required this.baseAmount,
    required this.settleCurrency,
    required this.settleAmount,
    required this.method,
    required this.receivedBy,
    required this.unallocated,
    required this.allocations,
    this.accountId,
    this.reference,
    this.note,
    this.voidedAt,
    this.voidedBy,
    this.voidReason,
  });

  factory Payment.fromJson(Map<String, Object?> json) {
    final Object? rows = json['allocations'];
    if (rows is! List<Object?>) {
      throw const FormatException('payment.allocations must be a list');
    }
    return Payment(
      paymentId: _string(json, 'paymentId'),
      receiptNo: _string(json, 'receiptNo'),
      customerId: _string(json, 'customerId'),
      status: PaymentStatus.parse(json['status']),
      paymentDate: BusinessDate.parse(_string(json, 'paymentDate')),
      tenderCurrency: _string(json, 'tenderCurrency'),
      tenderAmount: _string(json, 'tenderAmount'),
      fxRate: _string(json, 'fxRate'),
      baseAmount: _string(json, 'baseAmount'),
      settleCurrency: _string(json, 'settleCurrency'),
      settleAmount: _string(json, 'settleAmount'),
      method: PaymentMethod.parse(json['method']),
      accountId: _optionalString(json, 'accountId'),
      reference: _optionalString(json, 'reference'),
      note: _optionalString(json, 'note'),
      receivedBy: _string(json, 'receivedBy'),
      unallocated: _string(json, 'unallocated'),
      voidedAt: _optionalString(json, 'voidedAt'),
      voidedBy: _optionalString(json, 'voidedBy'),
      voidReason: _optionalString(json, 'voidReason'),
      allocations: <PaymentAllocation>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            PaymentAllocation.fromJson(row)
          else
            throw const FormatException('a payment allocation must be an object'),
      ],
    );
  }

  final String paymentId;
  final String receiptNo;
  final String customerId;
  final PaymentStatus status;
  final BusinessDate paymentDate;
  final String tenderCurrency;
  final String tenderAmount;
  final String fxRate;
  final String baseAmount;
  final String settleCurrency;
  final String settleAmount;
  final PaymentMethod method;
  final String? accountId;
  final String? reference;
  final String? note;
  final String receivedBy;

  /// The part of the receipt no invoice absorbed; the server keeps it on the
  /// customer's account.
  final String unallocated;
  final String? voidedAt;
  final String? voidedBy;
  final String? voidReason;
  final List<PaymentAllocation> allocations;

  bool get isVoided => status == PaymentStatus.voided;
}

/// One page of receipts.
final class PaymentPage {
  const PaymentPage({
    required this.payments,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory PaymentPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['payments'];
    if (rows is! List<Object?>) {
      throw const FormatException('payments must be a list');
    }
    return PaymentPage(
      payments: <Payment>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            Payment.fromJson(row)
          else
            throw const FormatException('a payment row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<Payment> payments;
  final int total;
  final int limit;
  final int offset;
}

/// One invoice the user allocated part of the receipt to.
final class AllocationInput {
  const AllocationInput({required this.invoiceId, required this.amount});

  final String invoiceId;
  final String amount;

  Map<String, Object?> toJson() => <String, Object?>{'invoiceId': invoiceId, 'amount': amount};
}

/// The `POST /v1/payments` body.
///
/// [allocations] is present only when the user chose the invoices by hand. An
/// absent list is the contract's auto-allocation: the server settles the
/// customer's oldest open invoices and keeps the rest as unallocated credit.
final class PaymentDraft {
  const PaymentDraft({
    required this.customerId,
    required this.tenderCurrency,
    required this.tenderAmount,
    required this.settleCurrency,
    required this.method,
    this.paymentDate,
    this.fxRate,
    this.settleAmount,
    this.accountId,
    this.reference,
    this.note,
    this.allocations,
  });

  final String customerId;
  final BusinessDate? paymentDate;
  final String tenderCurrency;
  final String tenderAmount;

  /// The base units for one unit of the settle currency.
  final String? fxRate;
  final String settleCurrency;
  final String? settleAmount;
  final PaymentMethod method;
  final String? accountId;
  final String? reference;
  final String? note;
  final List<AllocationInput>? allocations;

  Map<String, Object?> toJson() => <String, Object?>{
    'customerId': customerId,
    'paymentDate': ?paymentDate?.iso8601,
    'tenderCurrency': tenderCurrency,
    'tenderAmount': tenderAmount,
    'fxRate': ?fxRate,
    'settleCurrency': settleCurrency,
    'settleAmount': ?settleAmount,
    'method': method.wireName,
    'accountId': ?accountId,
    'reference': ?reference,
    'note': ?note,
    'allocations': ?allocations?.map((allocation) => allocation.toJson()).toList(),
  };
}

/// A saved receipt plus the server's rate warning for the answer, when it sent
/// one. The warning is informational: the payment was posted.
final class PaymentResult {
  const PaymentResult({required this.payment, this.deviationWarning});

  final Payment payment;

  /// The raw `X-Rate-Deviation-Warning` header; the server's own sentence.
  final String? deviationWarning;
}

/// The money rules the payment form shares with the server, kept in one place
/// so a screen cannot invent a different shape.
abstract final class PaymentRules {
  /// The contract's amount shape: a decimal string with at most six places.
  static final RegExp amount = RegExp(r'^\d{1,16}(\.\d{1,6})?$');

  /// The contract's rate shape: a positive decimal string.
  static final RegExp rate = RegExp(r'^\d{1,16}(\.\d{1,8})?$');

  /// Whether the two codes name the same currency; a same-currency receipt
  /// needs no rate and settles the tender amount exactly.
  static bool sameCurrency(String left, String right) =>
      left.trim().toUpperCase() == right.trim().toUpperCase();
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('payment.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('payment.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('payment.$key must be an integer, got $value');
}
