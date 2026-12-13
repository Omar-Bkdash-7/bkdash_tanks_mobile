/// A supplier as `GET /v1/suppliers` and its detail route send it (S5.1).
library;

/// One supplier: the list row and the detail snapshot are the same shape.
///
/// The contract sends every optional field as a present key that may be null,
/// so a missing key is a contract break and fails loudly instead of reading as
/// "no phone".
final class Supplier {
  const Supplier({
    required this.supplierId,
    required this.code,
    required this.name,
    required this.isActive,
    this.contactName,
    this.phone,
    this.email,
    this.address,
    this.taxNumber,
    this.defaultCurrency,
    this.paymentTermsDays,
    this.notes,
  });

  factory Supplier.fromJson(Map<String, Object?> json) {
    return Supplier(
      supplierId: _string(json, 'supplierId'),
      code: _string(json, 'code'),
      name: _string(json, 'name'),
      contactName: _optionalString(json, 'contactName'),
      phone: _optionalString(json, 'phone'),
      email: _optionalString(json, 'email'),
      address: _optionalString(json, 'address'),
      taxNumber: _optionalString(json, 'taxNumber'),
      defaultCurrency: _optionalString(json, 'defaultCurrency'),
      paymentTermsDays: _optionalInt(json, 'paymentTermsDays'),
      notes: _optionalString(json, 'notes'),
      isActive: _bool(json, 'isActive'),
    );
  }

  final String supplierId;
  final String code;
  final String name;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? address;
  final String? taxNumber;

  /// The currency this supplier is usually billed in, when the account set one.
  final String? defaultCurrency;
  final int? paymentTermsDays;
  final String? notes;

  /// A deactivated supplier keeps its history: the list still shows it, and no
  /// new document is raised for it.
  final bool isActive;
}

/// One page of suppliers with the total the server counted.
final class SupplierPage {
  const SupplierPage({
    required this.suppliers,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory SupplierPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['suppliers'];
    if (rows is! List<Object?>) {
      throw const FormatException('suppliers must be a list');
    }
    return SupplierPage(
      suppliers: <Supplier>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            Supplier.fromJson(row)
          else
            throw const FormatException('a supplier row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<Supplier> suppliers;
  final int total;
  final int limit;
  final int offset;
}

/// The master data a staff member writes on the create and edit forms.
///
/// The create route omits an absent optional field, while the update route
/// treats a present `null` as "clear" — [toJson] takes the difference so a form
/// cannot accidentally clear a field it never showed.
final class SupplierWrite {
  const SupplierWrite({
    required this.code,
    required this.name,
    this.contactName,
    this.phone,
    this.email,
    this.address,
    this.taxNumber,
    this.defaultCurrency,
    this.paymentTermsDays,
    this.notes,
    this.isActive,
  });

  factory SupplierWrite.of(Supplier supplier) => SupplierWrite(
    code: supplier.code,
    name: supplier.name,
    contactName: supplier.contactName,
    phone: supplier.phone,
    email: supplier.email,
    address: supplier.address,
    taxNumber: supplier.taxNumber,
    defaultCurrency: supplier.defaultCurrency,
    paymentTermsDays: supplier.paymentTermsDays,
    notes: supplier.notes,
  );

  /// The contract's code shape: 1..20 of letters, digits, dot, dash,
  /// underscore.
  static final RegExp codePattern = RegExp(r'^[A-Za-z0-9._-]{1,20}$');

  /// The contract's e-mail shape, checked before the request leaves.
  static final RegExp emailPattern = RegExp(
    r"^(?:[A-Za-z0-9_'+.-]+)@(?:[A-Za-z0-9][A-Za-z0-9-]*\.)+[A-Za-z]{2,}$",
  );

  final String code;
  final String name;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? address;
  final String? taxNumber;
  final String? defaultCurrency;
  final int? paymentTermsDays;
  final String? notes;

  /// Only the update route carries it; a create is active from the start.
  final bool? isActive;

  Map<String, Object?> toJson({required bool includeNulls}) {
    return <String, Object?>{
      'code': code,
      'name': name,
      if (includeNulls || contactName != null) 'contactName': contactName,
      if (includeNulls || phone != null) 'phone': phone,
      if (includeNulls || email != null) 'email': email,
      if (includeNulls || address != null) 'address': address,
      if (includeNulls || taxNumber != null) 'taxNumber': taxNumber,
      if (includeNulls || defaultCurrency != null) 'defaultCurrency': defaultCurrency,
      if (includeNulls || paymentTermsDays != null) 'paymentTermsDays': paymentTermsDays,
      if (includeNulls || notes != null) 'notes': notes,
      if (isActive != null) 'isActive': isActive,
    };
  }
}

/// One opening-balance intent for one currency.
///
/// The amount is signed, and its sign is the supplier's side of the ledger:
/// positive is what we owe the supplier (design/04).
final class SupplierOpeningBalance {
  const SupplierOpeningBalance({
    required this.currency,
    required this.amount,
    required this.businessDate,
    this.fxRate,
    this.note,
    this.allowNonEmpty = false,
  });

  final String currency;
  final String amount;
  final DateTime businessDate;
  final String? fxRate;
  final String? note;

  /// 409 `entries_exist` is the server saying the ledger already moved; the
  /// screen offers this flag only after that refusal.
  final bool allowNonEmpty;

  Map<String, Object?> toJson() => <String, Object?>{
    'currency': currency,
    'amount': amount,
    'businessDate': _dateOnly(businessDate),
    if (fxRate != null) 'fxRate': fxRate,
    if (note != null && note!.isNotEmpty) 'note': note,
    if (allowNonEmpty) 'allowNonEmpty': true,
  };
}

String _dateOnly(DateTime value) {
  final String month = value.month.toString().padLeft(2, '0');
  final String day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('supplier.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) {
    throw FormatException('supplier.$key must be present, even when null');
  }
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('supplier.$key must be a string or null, got $value');
}

int? _optionalInt(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) {
    throw FormatException('supplier.$key must be present, even when null');
  }
  final Object? value = map[key];
  if (value == null) return null;
  if (value is int) return value;
  throw FormatException('supplier.$key must be an integer or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('supplier.$key must be an integer, got $value');
}

bool _bool(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is bool) return value;
  throw FormatException('supplier.$key must be a boolean, got $value');
}
