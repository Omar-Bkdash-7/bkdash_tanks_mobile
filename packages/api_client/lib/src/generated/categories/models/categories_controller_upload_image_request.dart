import 'categories_controller_upload_image_request_content_type.dart';

class CategoriesControllerUploadImageRequest {
  const CategoriesControllerUploadImageRequest({
    required this.contentType,
    required this.dataBase64,
  });

  factory CategoriesControllerUploadImageRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CategoriesControllerUploadImageRequest(
      contentType: CategoriesControllerUploadImageRequestContentType.fromJson(json["contentType"]),
      dataBase64: json["dataBase64"] as String,
    );
  }

  final CategoriesControllerUploadImageRequestContentType contentType;

  final String dataBase64;

  static const _knownKeys = <String>{"contentType", "dataBase64"};

  Map<String, Object?> toJson() => {
    "contentType": this.contentType.toJson(),
    "dataBase64": this.dataBase64,
  };
}
