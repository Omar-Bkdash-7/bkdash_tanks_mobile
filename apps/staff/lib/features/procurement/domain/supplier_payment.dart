import 'package:bkdash_core/bkdash_core.dart';

/// A supplier payment is either standing or reversed; there is no draft.
enum SupplierPaymentStatus {
  confirmed('CONFIRMED'),
  voided('VOIDED');

  const SupplierPaymentStatus(this.wireName);

  final String wireName;

  static SupplierPaymentStatus parse(Object? value) {
    for (final status in SupplierPaymentStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown supplier payment status: $value');
  }
}

enum SupplierPaymentMethod {
  cash('CASH'),
  bankTransfer('BANK_TRANSFER'),
  other('OTHER');

  const SupplierPaymentMethod(this.wireName);

  final String wireName;

  static SupplierPaymentMethod parse(Object? value) {
    for (final method in SupplierPaymentMethod.values) {
      if (method.wireName == value) return method;
    }
    throw FormatException('unknown supplier payment method: $value');
  }
}

/// One invoice a payment settled.
final class SupplierPaymentAllocation {
  const SupplierPaymentAllocation({
    required this.allocationId,
    required this.invoiceId,
    required this.amount,
  });

  factory SupplierPaymentAllocation.fromJson(Map<String, Object?> json) {
    return SupplierPaymentAllocation(
      allocationId: _string(json, 'allocationId'),
      invoiceId: _string(json, 'invoiceId'),
      amount: _string(json, 'amount'),
    );
  }

  final String allocationId;
  final String invoiceId;

  /// The amount applied to this invoice, in the settlement currency.
  final String amount;
}

/// One supplier payment: the list row and the detail are the same shape.
final class SupplierPayment {
  const SupplierPayment({
    required this.paymentId,
    required this.docNo,
    required this.supplierId,
    required this.status,
    required this.paymentDate,
    required this.tenderCurrency,
    required this.tenderAmount,
    required this.fxRate,
    required this.settleCurrency,
    required this.settleAmount,
    required this.method,
    required this.unallocated,
    required this.allocations,
    this.accountId,
    this.reference,
    this.note,
    this.voidReason,
  });

  factory SupplierPayment.fromJson(Map<String, Object?> json) {
    final Object? rows = json['allocations'];
    if (rows is! List<Object?>) {
      throw const FormatException('supplier payment.allocations must be a list');
    }
    return SupplierPayment(
      paymentId: _string(json, 'paymentId'),
      docNo: _string(json, 'docNo'),
      supplierId: _string(json, 'supplierId'),
      status: SupplierPaymentStatus.parse(json['status']),
      paymentDate: BusinessDate.parse(_string(json, 'paymentDate')),
      tenderCurrency: _string(json, 'tenderCurrency'),
      tenderAmount: _string(json, 'tenderAmount'),
      fxRate: _string(json, 'fxRate'),
      settleCurrency: _string(json, 'settleCurrency'),
      settleAmount: _string(json, 'settleAmount'),
      method: SupplierPaymentMethod.parse(json['method']),
      accountId: _optionalString(json, 'accountId'),
      reference: _optionalString(json, 'reference'),
      note: _optionalString(json, 'note'),
      unallocated: _string(json, 'unallocated'),
      voidReason: _optionalString(json, 'voidReason'),
      allocations: <SupplierPaymentAllocation>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            SupplierPaymentAllocation.fromJson(row)
          else
            throw const FormatException('a supplier payment allocation must be an object'),
      ],
    );
  }

  final String paymentId;
  final String docNo;
  final String supplierId;
  final SupplierPaymentStatus status;
  final BusinessDate paymentDate;

  /// What was handed over: the money in the hand, in its own currency.
  final String tenderCurrency;
  final String tenderAmount;
  final String fxRate;

  /// The debt the payment cleared, in the supplier's currency.
  final String settleCurrency;
  final String settleAmount;
  final SupplierPaymentMethod method;
  final String? accountId;
  final String? reference;
  final String? note;

  /// The part of the payment that no invoice needed; it stays a credit with the
  /// supplier.
  final String unallocated;
  final String? voidReason;
  final List<SupplierPaymentAllocation> allocations;

  bool get isVoided => status == SupplierPaymentStatus.voided;
}

/// One page of supplier payments.
final class SupplierPaymentPage {
  const SupplierPaymentPage({
    required this.payments,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory SupplierPaymentPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['payments'];
    if (rows is! List<Object?>) {
      throw const FormatException('supplier payments must be a list');
    }
    return SupplierPaymentPage(
      payments: <SupplierPayment>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            SupplierPayment.fromJson(row)
          else
            throw const FormatException('a supplier payment row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<SupplierPayment> payments;
  final int total;
  final int limit;
  final int offset;
}

/// One allocation the form asks for: an invoice and the amount it clears.
final class SupplierPaymentAllocationInput {
  const SupplierPaymentAllocationInput({required this.invoiceId, required this.amount});

  final String invoiceId;
  final String amount;

  Map<String, Object?> toJson() => <String, Object?>{'invoiceId': invoiceId, 'amount': amount};
}

/// The `POST /v1/supplier-payments` body.
///
/// Without allocations the server pays the oldest due invoices first and leaves
/// any surplus as a credit, so an empty list is not the same as "no allocation".
final class SupplierPaymentWrite {
  const SupplierPaymentWrite({
    required this.supplierId,
    required this.paymentDate,
    required this.tenderCurrency,
    required this.tenderAmount,
    required this.settleCurrency,
    required this.method,
    this.fxRate,
    this.settleAmount,
    this.accountId,
    this.reference,
    this.note,
    this.allocations,
  });

  final String supplierId;
  final BusinessDate paymentDate;
  final String tenderCurrency;
  final String tenderAmount;
  final String? fxRate;
  final String settleCurrency;
  final String? settleAmount;
  final SupplierPaymentMethod method;
  final String? accountId;
  final String? reference;
  final String? note;
  final List<SupplierPaymentAllocationInput>? allocations;

  Map<String, Object?> toJson() => <String, Object?>{
    'supplierId': supplierId,
    'paymentDate': paymentDate.iso8601,
    'tenderCurrency': tenderCurrency,
    'tenderAmount': tenderAmount,
    'fxRate': ?fxRate,
    'settleCurrency': settleCurrency,
    'settleAmount': ?settleAmount,
    'method': method.wireName,
    'accountId': ?accountId,
    'reference': ?reference,
    'note': ?note,
    if (allocations != null)
      'allocations': <Map<String, Object?>>[for (final line in allocations!) line.toJson()],
  };
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('supplier payment.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('supplier payment.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('supplier payment.$key must be an integer, got $value');
}
