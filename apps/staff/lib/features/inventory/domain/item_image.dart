import 'dart:typed_data';

/// The largest image the service accepts (decoded bytes).
const int itemImageMaxBytes = 5 * 1024 * 1024;

/// The image formats the upload route accepts.
const Set<String> itemImageContentTypes = <String>{'image/jpeg', 'image/png', 'image/webp'};

/// The stored image returned by `POST /v1/items/images`.
final class ItemImageUpload {
  const ItemImageUpload({required this.imageKey, required this.imageUrl});

  factory ItemImageUpload.fromJson(Map<String, Object?> json) {
    final Object? key = json['imageKey'];
    final Object? url = json['imageUrl'];
    if (key is! String || key.isEmpty || url is! String || url.isEmpty) {
      throw const FormatException('an uploaded image needs imageKey and imageUrl');
    }
    return ItemImageUpload(imageKey: key, imageUrl: url);
  }

  final String imageKey;
  final String imageUrl;
}

/// Reads the content type from the file's magic bytes.
///
/// The picker's own MIME hint is not always present, and the server validates
/// the bytes, so the client checks the same signature before uploading.
String? detectItemImageContentType(Uint8List bytes) {
  if (bytes.length >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A) {
    return 'image/png';
  }
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  return null;
}
