class ItemsControllerUploadImageResponse {
  const ItemsControllerUploadImageResponse({required this.imageKey, required this.imageUrl});

  factory ItemsControllerUploadImageResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ItemsControllerUploadImageResponse(
      imageKey: json["imageKey"] as String,
      imageUrl: json["imageUrl"] as String,
    );
  }

  final String imageKey;

  final String imageUrl;

  static const _knownKeys = <String>{"imageKey", "imageUrl"};

  Map<String, Object?> toJson() => {"imageKey": this.imageKey, "imageUrl": this.imageUrl};
}
