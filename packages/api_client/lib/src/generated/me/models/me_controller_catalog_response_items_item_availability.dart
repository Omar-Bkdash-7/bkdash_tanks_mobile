class MeControllerCatalogResponseItemsItemAvailability {
  const MeControllerCatalogResponseItemsItemAvailability({
    required this.onHand,
    required this.reserved,
    required this.available,
  });

  factory MeControllerCatalogResponseItemsItemAvailability.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return MeControllerCatalogResponseItemsItemAvailability(
      onHand: json["onHand"] as String,
      reserved: json["reserved"] as String,
      available: json["available"] as String,
    );
  }

  final String onHand;

  final String reserved;

  final String available;

  static const _knownKeys = <String>{"onHand", "reserved", "available"};

  Map<String, Object?> toJson() => {
    "onHand": this.onHand,
    "reserved": this.reserved,
    "available": this.available,
  };
}
