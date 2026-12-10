/// A customer as `GET /v1/customers` and its detail route send it
/// (design/03).
library;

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
    this.city,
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
      city: _optionalString(json, 'city'),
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
  final String? city;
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
