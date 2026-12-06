import 'customers_list_response_customers_item_status.dart';
import 'customers_list_response_customers_item_type.dart';

class CustomersListResponseCustomersItem {
  const CustomersListResponseCustomersItem({
    required this.customerId,
    required this.code,
    required this.type,
    required this.status,
    required this.name,
    required this.contactName,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.userId,
    required this.priceListId,
    required this.creditLimitBase,
    required this.paymentTermsDays,
    required this.taxNumber,
    required this.mergedIntoId,
    required this.notes,
  });

  factory CustomersListResponseCustomersItem.fromJson(Map<String, Object?> json) {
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
    if (!json.containsKey("city")) {
      throw ArgumentError("Missing required property: city");
    }
    if (!json.containsKey("userId")) {
      throw ArgumentError("Missing required property: userId");
    }
    if (!json.containsKey("priceListId")) {
      throw ArgumentError("Missing required property: priceListId");
    }
    if (!json.containsKey("creditLimitBase")) {
      throw ArgumentError("Missing required property: creditLimitBase");
    }
    if (!json.containsKey("paymentTermsDays")) {
      throw ArgumentError("Missing required property: paymentTermsDays");
    }
    if (!json.containsKey("taxNumber")) {
      throw ArgumentError("Missing required property: taxNumber");
    }
    if (!json.containsKey("mergedIntoId")) {
      throw ArgumentError("Missing required property: mergedIntoId");
    }
    if (!json.containsKey("notes")) {
      throw ArgumentError("Missing required property: notes");
    }
    return CustomersListResponseCustomersItem(
      customerId: json["customerId"] as String,
      code: json["code"] as String,
      type: CustomersListResponseCustomersItemType.fromJson(json["type"]),
      status: CustomersListResponseCustomersItemStatus.fromJson(json["status"]),
      name: json["name"] as String,
      contactName: json["contactName"] as String?,
      phone: json["phone"] as String?,
      email: json["email"] as String?,
      address: json["address"] as String?,
      city: json["city"] as String?,
      userId: json["userId"] as String?,
      priceListId: json["priceListId"] as String?,
      creditLimitBase: json["creditLimitBase"] as String?,
      paymentTermsDays: json["paymentTermsDays"] == null
          ? null
          : _readJsonInteger(json["paymentTermsDays"]),
      taxNumber: json["taxNumber"] as String?,
      mergedIntoId: json["mergedIntoId"] as String?,
      notes: json["notes"] as String?,
    );
  }

  final String customerId;

  final String code;

  final CustomersListResponseCustomersItemType type;

  final CustomersListResponseCustomersItemStatus status;

  final String name;

  final String? contactName;

  final String? phone;

  final String? email;

  final String? address;

  final String? city;

  final String? userId;

  final String? priceListId;

  final String? creditLimitBase;

  final int? paymentTermsDays;

  final String? taxNumber;

  final String? mergedIntoId;

  final String? notes;

  static const _knownKeys = <String>{
    "customerId",
    "code",
    "type",
    "status",
    "name",
    "contactName",
    "phone",
    "email",
    "address",
    "city",
    "userId",
    "priceListId",
    "creditLimitBase",
    "paymentTermsDays",
    "taxNumber",
    "mergedIntoId",
    "notes",
  };

  Map<String, Object?> toJson() => {
    "customerId": this.customerId,
    "code": this.code,
    "type": this.type.toJson(),
    "status": this.status.toJson(),
    "name": this.name,
    "contactName": this.contactName,
    "phone": this.phone,
    "email": this.email,
    "address": this.address,
    "city": this.city,
    "userId": this.userId,
    "priceListId": this.priceListId,
    "creditLimitBase": this.creditLimitBase,
    "paymentTermsDays": this.paymentTermsDays,
    "taxNumber": this.taxNumber,
    "mergedIntoId": this.mergedIntoId,
    "notes": this.notes,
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
