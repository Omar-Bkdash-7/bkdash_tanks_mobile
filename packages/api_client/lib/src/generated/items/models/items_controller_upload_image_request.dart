import 'items_controller_upload_image_request_content_type.dart';

class ItemsControllerUploadImageRequest {
  const ItemsControllerUploadImageRequest({required this.contentType, required this.dataBase64});

  factory ItemsControllerUploadImageRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ItemsControllerUploadImageRequest(
      contentType: ItemsControllerUploadImageRequestContentType.fromJson(json["contentType"]),
      dataBase64: json["dataBase64"] as String,
    );
  }

  final ItemsControllerUploadImageRequestContentType contentType;

  final String dataBase64;

  static const _knownKeys = <String>{"contentType", "dataBase64"};

  Map<String, Object?> toJson() => {
    "contentType": this.contentType.toJson(),
    "dataBase64": this.dataBase64,
  };
}
