import 'customer_update_request_status.dart';
import 'customer_update_request_type.dart';

class CustomerUpdateRequest {
  const CustomerUpdateRequest({
    this.code,
    this.type,
    this.status,
    this.name,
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

  factory CustomerUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CustomerUpdateRequest(
      code: json.containsKey("code") ? json["code"] as String : null,
      type: json.containsKey("type") ? CustomerUpdateRequestType.fromJson(json["type"]) : null,
      status: json.containsKey("status")
          ? CustomerUpdateRequestStatus.fromJson(json["status"])
          : null,
      name: json.containsKey("name") ? json["name"] as String : null,
      contactName: json.containsKey("contactName") ? json["contactName"] as String? : null,
      phone: json.containsKey("phone") ? json["phone"] as String? : null,
      email: json.containsKey("email") ? json["email"] as String? : null,
      address: json.containsKey("address") ? json["address"] as String? : null,
      city: json.containsKey("city") ? json["city"] as String? : null,
      priceListId: json.containsKey("priceListId") ? json["priceListId"] as String? : null,
      creditLimitBase: json.containsKey("creditLimitBase")
          ? json["creditLimitBase"] as String?
          : null,
      paymentTermsDays: json.containsKey("paymentTermsDays")
          ? json["paymentTermsDays"] == null
                ? null
                : _readJsonInteger(json["paymentTermsDays"])
          : null,
      taxNumber: json.containsKey("taxNumber") ? json["taxNumber"] as String? : null,
      notes: json.containsKey("notes") ? json["notes"] as String? : null,
    );
  }

  final String? code;

  final CustomerUpdateRequestType? type;

  final CustomerUpdateRequestStatus? status;

  final String? name;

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

  static const _knownKeys = <String>{
    "code",
    "type",
    "status",
    "name",
    "contactName",
    "phone",
    "email",
    "address",
    "city",
    "priceListId",
    "creditLimitBase",
    "paymentTermsDays",
    "taxNumber",
    "notes",
  };

  Map<String, Object?> toJson() => {
    if (this.code != null) "code": this.code,
    if (this.type != null) "type": this.type?.toJson(),
    if (this.status != null) "status": this.status?.toJson(),
    if (this.name != null) "name": this.name,
    if (this.contactName != null) "contactName": this.contactName,
    if (this.phone != null) "phone": this.phone,
    if (this.email != null) "email": this.email,
    if (this.address != null) "address": this.address,
    if (this.city != null) "city": this.city,
    if (this.priceListId != null) "priceListId": this.priceListId,
    if (this.creditLimitBase != null) "creditLimitBase": this.creditLimitBase,
    if (this.paymentTermsDays != null) "paymentTermsDays": this.paymentTermsDays,
    if (this.taxNumber != null) "taxNumber": this.taxNumber,
    if (this.notes != null) "notes": this.notes,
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
