import 'accounts_controller_create_request_type.dart';

class AccountsControllerCreateRequest {
  const AccountsControllerCreateRequest({
    required this.code,
    required this.name,
    required this.type,
    required this.currency,
    this.openingBalance = "0",
    required this.openingDate,
    this.isDefault = false,
  });

  factory AccountsControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AccountsControllerCreateRequest(
      code: json["code"] as String,
      name: json["name"] as String,
      type: AccountsControllerCreateRequestType.fromJson(json["type"]),
      currency: json["currency"] as String,
      openingBalance: json.containsKey("openingBalance") ? json["openingBalance"] as String : "0",
      openingDate: json["openingDate"] as String,
      isDefault: json.containsKey("isDefault") ? json["isDefault"] as bool : false,
    );
  }

  final String code;

  final String name;

  final AccountsControllerCreateRequestType type;

  final String currency;

  final String openingBalance;

  final String openingDate;

  final bool isDefault;

  static const _knownKeys = <String>{
    "code",
    "name",
    "type",
    "currency",
    "openingBalance",
    "openingDate",
    "isDefault",
  };

  Map<String, Object?> toJson() => {
    "code": this.code,
    "name": this.name,
    "type": this.type.toJson(),
    "currency": this.currency,
    "openingBalance": this.openingBalance,
    "openingDate": this.openingDate,
    "isDefault": this.isDefault,
  };
}
