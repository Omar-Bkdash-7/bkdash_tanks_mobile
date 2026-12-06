class SuppliersListResponseSuppliersItem {
  const SuppliersListResponseSuppliersItem({
    required this.supplierId,
    required this.code,
    required this.name,
    required this.contactName,
    required this.phone,
    required this.email,
    required this.address,
    required this.taxNumber,
    required this.defaultCurrency,
    required this.paymentTermsDays,
    required this.notes,
    required this.isActive,
  });

  factory SuppliersListResponseSuppliersItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("contactName")) {
      throw ArgumentError("Missing required property: contactName");
    }
    if (!json.containsKey("phone")) {
      throw ArgumentError("Missing required property: phone");
    }
    if (!json.containsKey("email")) {
      throw ArgumentError("Missing required property: email");
    }
    if (!json.containsKey("address")) {
      throw ArgumentError("Missing required property: address");
    }
    if (!json.containsKey("taxNumber")) {
      throw ArgumentError("Missing required property: taxNumber");
    }
    if (!json.containsKey("defaultCurrency")) {
      throw ArgumentError("Missing required property: defaultCurrency");
    }
    if (!json.containsKey("paymentTermsDays")) {
      throw ArgumentError("Missing required property: paymentTermsDays");
    }
    if (!json.containsKey("notes")) {
      throw ArgumentError("Missing required property: notes");
    }
    return SuppliersListResponseSuppliersItem(
      supplierId: json["supplierId"] as String,
      code: json["code"] as String,
      name: json["name"] as String,
      contactName: json["contactName"] as String?,
      phone: json["phone"] as String?,
      email: json["email"] as String?,
      address: json["address"] as String?,
      taxNumber: json["taxNumber"] as String?,
      defaultCurrency: json["defaultCurrency"] as String?,
      paymentTermsDays: json["paymentTermsDays"] == null
          ? null
          : _readJsonInteger(json["paymentTermsDays"]),
      notes: json["notes"] as String?,
      isActive: json["isActive"] as bool,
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

  final String? defaultCurrency;

  final int? paymentTermsDays;

  final String? notes;

  final bool isActive;

  static const _knownKeys = <String>{
    "supplierId",
    "code",
    "name",
    "contactName",
    "phone",
    "email",
    "address",
    "taxNumber",
    "defaultCurrency",
    "paymentTermsDays",
    "notes",
    "isActive",
  };

  Map<String, Object?> toJson() => {
    "supplierId": this.supplierId,
    "code": this.code,
    "name": this.name,
    "contactName": this.contactName,
    "phone": this.phone,
    "email": this.email,
    "address": this.address,
    "taxNumber": this.taxNumber,
    "defaultCurrency": this.defaultCurrency,
    "paymentTermsDays": this.paymentTermsDays,
    "notes": this.notes,
    "isActive": this.isActive,
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
