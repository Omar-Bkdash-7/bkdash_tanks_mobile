class PriceListUpdateRequest {
  const PriceListUpdateRequest({this.code, this.name, this.isDefault, this.isActive});

  factory PriceListUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PriceListUpdateRequest(
      code: json.containsKey("code") ? json["code"] as String : null,
      name: json.containsKey("name") ? json["name"] as String : null,
      isDefault: json.containsKey("isDefault") ? json["isDefault"] as bool : null,
      isActive: json.containsKey("isActive") ? json["isActive"] as bool : null,
    );
  }

  final String? code;

  final String? name;

  final bool? isDefault;

  final bool? isActive;

  static const _knownKeys = <String>{"code", "name", "isDefault", "isActive"};

  Map<String, Object?> toJson() => {
    if (this.code != null) "code": this.code,
    if (this.name != null) "name": this.name,
    if (this.isDefault != null) "isDefault": this.isDefault,
    if (this.isActive != null) "isActive": this.isActive,
  };
}
