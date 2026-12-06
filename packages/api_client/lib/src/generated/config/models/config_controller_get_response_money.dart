class ConfigControllerGetResponseMoney {
  const ConfigControllerGetResponseMoney({
    required this.amountDecimals,
    required this.priceDecimals,
    required this.quantityDecimals,
  });

  factory ConfigControllerGetResponseMoney.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ConfigControllerGetResponseMoney(
      amountDecimals: _readJsonInteger(json["amountDecimals"]),
      priceDecimals: _readJsonInteger(json["priceDecimals"]),
      quantityDecimals: _readJsonInteger(json["quantityDecimals"]),
    );
  }

  final int amountDecimals;

  final int priceDecimals;

  final int quantityDecimals;

  static const _knownKeys = <String>{"amountDecimals", "priceDecimals", "quantityDecimals"};

  Map<String, Object?> toJson() => {
    "amountDecimals": this.amountDecimals,
    "priceDecimals": this.priceDecimals,
    "quantityDecimals": this.quantityDecimals,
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
