/// A customer as `GET /v1/customers` and its detail route send it
/// (design/03).
library;

import 'package:bkdash_core/bkdash_core.dart';

/// What a customer buys under: the contract's three account kinds.
enum CustomerType {
  wholesale('WHOLESALE'),
  retail('RETAIL'),
  walkIn('WALK_IN');

  const CustomerType(this.wireName);

  final String wireName;

  /// The contract value; an unknown one fails loudly instead of inventing a
  /// type the server never sent.
  static CustomerType parse(Object? value) =>
      tryParse(value) ?? (throw FormatException('unknown customer type: $value'));

  /// The contract value, or null when a URL carries a filter this list does
  /// not know (an order status reaches Sales through the home queue).
  static CustomerType? tryParse(Object? value) {
    for (final type in CustomerType.values) {
      if (type.wireName == value) return type;
    }
    return null;
  }
}

/// Where the account stands; `PENDING_APPROVAL` is the customer-app
/// registration the staff approves in S2.2.
enum CustomerStatus {
  pendingApproval('PENDING_APPROVAL'),
  active('ACTIVE'),
  blocked('BLOCKED'),
  merged('MERGED');

  const CustomerStatus(this.wireName);

  final String wireName;

  static CustomerStatus parse(Object? value) =>
      tryParse(value) ?? (throw FormatException('unknown customer status: $value'));

  /// The contract value, or null when a URL carries a filter this list does
  /// not know (`REQUESTED` orders and `DRAFT` invoices reach Sales too).
  static CustomerStatus? tryParse(Object? value) {
    for (final status in CustomerStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }
}

/// One customer: the list row and the detail snapshot are the same shape.
final class Customer {
  const Customer({
    required this.customerId,
    required this.code,
    required this.type,
    required this.status,
    required this.name,
    this.contactName,
    this.phone,
    this.email,
    this.address,
    this.city,
    this.userId,
    this.priceListId,
    this.creditLimitBase,
    this.paymentTermsDays,
    this.taxNumber,
    this.notes,
    this.mergedIntoId,
  });

  factory Customer.fromJson(Map<String, Object?> json) {
    return Customer(
      customerId: _string(json, 'customerId'),
      code: _string(json, 'code'),
      type: CustomerType.parse(json['type']),
      status: CustomerStatus.parse(json['status']),
      name: _string(json, 'name'),
      contactName: _optionalString(json, 'contactName'),
      phone: _optionalString(json, 'phone'),
      email: _optionalString(json, 'email'),
      address: _optionalString(json, 'address'),
      city: _optionalString(json, 'city'),
      userId: _optionalString(json, 'userId'),
      priceListId: _optionalString(json, 'priceListId'),
      creditLimitBase: _optionalString(json, 'creditLimitBase'),
      paymentTermsDays: _optionalInt(json, 'paymentTermsDays'),
      taxNumber: _optionalString(json, 'taxNumber'),
      notes: _optionalString(json, 'notes'),
      mergedIntoId: _optionalString(json, 'mergedIntoId'),
    );
  }

  final String customerId;
  final String code;
  final CustomerType type;
  final CustomerStatus status;
  final String name;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? address;
  final String? city;

  /// The customer-app account behind a self-registration, when there is one.
  final String? userId;
  final String? priceListId;

  /// The credit limit in the base currency, as the contract sends it.
  final String? creditLimitBase;
  final int? paymentTermsDays;
  final String? taxNumber;
  final String? notes;

  /// The surviving customer when this record was merged away.
  final String? mergedIntoId;

  /// The line under the name in a list row: the code and the kind.
  String get subtitle => '$code · ${type.wireName}';
}

/// One page of the list with the total the server counted.
final class CustomerPage {
  const CustomerPage({
    required this.customers,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory CustomerPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['customers'];
    if (rows is! List<Object?>) {
      throw const FormatException('customers must be a list');
    }
    return CustomerPage(
      customers: <Customer>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            Customer.fromJson(row)
          else
            throw const FormatException('a customer row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<Customer> customers;
  final int total;
  final int limit;
  final int offset;
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('customer.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('customer.$key must be a string or null, got $value');
}

int? _optionalInt(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is int) return value;
  throw FormatException('customer.$key must be an integer or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('customer.$key must be an integer, got $value');
}

/// The master data a staff member writes on the create and edit forms.
///
/// The contract's create route omits absent optional fields, while the update
/// route treats a present `null` as "clear" — [toJson] takes the difference so a
/// form cannot accidentally clear a field it never showed.
final class CustomerWrite {
  const CustomerWrite({
    required this.code,
    required this.type,
    required this.name,
    this.contactName,
    this.phone,
    this.email,
    this.address,
    this.city,
    this.priceListId,
    this.creditLimitBase,
    this.paymentTermsDays,
    this.taxNumber,
    this.notes,
  });

  factory CustomerWrite.of(Customer customer) => CustomerWrite(
    code: customer.code,
    type: customer.type,
    name: customer.name,
    contactName: customer.contactName,
    phone: customer.phone,
    email: customer.email,
    address: customer.address,
    city: customer.city,
    priceListId: customer.priceListId,
    creditLimitBase: customer.creditLimitBase,
    paymentTermsDays: customer.paymentTermsDays,
    taxNumber: customer.taxNumber,
    notes: customer.notes,
  );

  /// The contract's code shape: 1..20 of letters, digits, dot, dash,
  /// underscore.
  static final RegExp codePattern = RegExp(r'^[A-Za-z0-9._-]{1,20}$');

  /// The contract's amount shape for the credit limit: ≤ 2 decimals.
  static final RegExp amountPattern = RegExp(r'^\d{1,16}(\.\d{1,2})?$');

  final String code;
  final CustomerType type;
  final String name;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? address;
  final String? city;
  final String? priceListId;
  final String? creditLimitBase;
  final int? paymentTermsDays;
  final String? taxNumber;
  final String? notes;

  Map<String, Object?> toJson({required bool includeNulls}) {
    final map = <String, Object?>{
      'code': code,
      'type': type.wireName,
      'name': name,
      if (includeNulls || contactName != null) 'contactName': contactName,
      if (includeNulls || phone != null) 'phone': phone,
      if (includeNulls || email != null) 'email': email,
      if (includeNulls || address != null) 'address': address,
      if (includeNulls || city != null) 'city': city,
      if (includeNulls || priceListId != null) 'priceListId': priceListId,
      if (includeNulls || creditLimitBase != null) 'creditLimitBase': creditLimitBase,
      if (includeNulls || paymentTermsDays != null) 'paymentTermsDays': paymentTermsDays,
      if (includeNulls || taxNumber != null) 'taxNumber': taxNumber,
      if (includeNulls || notes != null) 'notes': notes,
    };
    return map;
  }
}

/// The two records a merge answers: the survivor and the tombstone.
final class CustomerMergeResult {
  const CustomerMergeResult({required this.customer, required this.merged});

  factory CustomerMergeResult.fromJson(Map<String, Object?> json) {
    final Object? customer = json['customer'];
    final Object? merged = json['merged'];
    if (customer is! Map<String, Object?> || merged is! Map<String, Object?>) {
      throw const FormatException('a merge must answer both customers');
    }
    return CustomerMergeResult(
      customer: Customer.fromJson(customer),
      merged: Customer.fromJson(merged),
    );
  }

  /// The customer the account now belongs to.
  final Customer customer;

  /// The source record, now `MERGED`.
  final Customer merged;
}

/// One opening-balance intent; the amount is signed (positive = owes us).
final class OpeningBalanceWrite {
  const OpeningBalanceWrite({
    required this.currency,
    required this.amount,
    required this.businessDate,
    this.fxRate,
    this.note,
    this.allowNonEmpty = false,
  });

  final String currency;
  final String amount;
  final BusinessDate businessDate;
  final String? fxRate;
  final String? note;
  final bool allowNonEmpty;

  Map<String, Object?> toJson() => <String, Object?>{
    'currency': currency,
    'amount': amount,
    'businessDate': businessDate.iso8601,
    if (fxRate != null) 'fxRate': fxRate,
    if (note != null && note!.isNotEmpty) 'note': note,
    if (allowNonEmpty) 'allowNonEmpty': true,
  };
}
