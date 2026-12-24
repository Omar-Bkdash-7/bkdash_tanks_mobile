class ItemImage {
  const ItemImage({required this.imageKey, required this.imageUrl});

  factory ItemImage.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ItemImage(imageKey: json["imageKey"] as String, imageUrl: json["imageUrl"] as String);
  }

  final String imageKey;

  final String imageUrl;

  static const _knownKeys = <String>{"imageKey", "imageUrl"};

  Map<String, Object?> toJson() => {"imageKey": this.imageKey, "imageUrl": this.imageUrl};
}
