class PriceListsListResponsePriceListsItem {
  const PriceListsListResponsePriceListsItem({
    required this.priceListId,
    required this.code,
    required this.name,
    required this.isDefault,
    required this.isActive,
  });

  factory PriceListsListResponsePriceListsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PriceListsListResponsePriceListsItem(
      priceListId: json["priceListId"] as String,
      code: json["code"] as String,
      name: json["name"] as String,
      isDefault: json["isDefault"] as bool,
      isActive: json["isActive"] as bool,
    );
  }

  final String priceListId;

  final String code;

  final String name;

  final bool isDefault;

  final bool isActive;

  static const _knownKeys = <String>{"priceListId", "code", "name", "isDefault", "isActive"};

  Map<String, Object?> toJson() => {
    "priceListId": this.priceListId,
    "code": this.code,
    "name": this.name,
    "isDefault": this.isDefault,
    "isActive": this.isActive,
  };
}
