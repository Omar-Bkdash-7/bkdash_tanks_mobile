class SuppliersControllerUpdateRequest {
  const SuppliersControllerUpdateRequest({
    this.code,
    this.name,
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

  factory SuppliersControllerUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SuppliersControllerUpdateRequest(
      code: json.containsKey("code") ? json["code"] as String : null,
      name: json.containsKey("name") ? json["name"] as String : null,
      contactName: json.containsKey("contactName") ? json["contactName"] as String : null,
      phone: json.containsKey("phone") ? json["phone"] as String : null,
      email: json.containsKey("email") ? json["email"] as String : null,
      address: json.containsKey("address") ? json["address"] as String : null,
      taxNumber: json.containsKey("taxNumber") ? json["taxNumber"] as String : null,
      defaultCurrency: json.containsKey("defaultCurrency")
          ? json["defaultCurrency"] as String
          : null,
      paymentTermsDays: json.containsKey("paymentTermsDays")
          ? _readJsonInteger(json["paymentTermsDays"])
          : null,
      notes: json.containsKey("notes") ? json["notes"] as String : null,
      isActive: json.containsKey("isActive") ? json["isActive"] as bool : null,
    );
  }

  final String? code;

  final String? name;

  final String? contactName;

  final String? phone;

  final String? email;

  final String? address;

  final String? taxNumber;

  final String? defaultCurrency;

  final int? paymentTermsDays;

  final String? notes;

  final bool? isActive;

  static const _knownKeys = <String>{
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
    if (this.code != null) "code": this.code,
    if (this.name != null) "name": this.name,
    if (this.contactName != null) "contactName": this.contactName,
    if (this.phone != null) "phone": this.phone,
    if (this.email != null) "email": this.email,
    if (this.address != null) "address": this.address,
    if (this.taxNumber != null) "taxNumber": this.taxNumber,
    if (this.defaultCurrency != null) "defaultCurrency": this.defaultCurrency,
    if (this.paymentTermsDays != null) "paymentTermsDays": this.paymentTermsDays,
    if (this.notes != null) "notes": this.notes,
    if (this.isActive != null) "isActive": this.isActive,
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
