import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/item_image.dart';

/// One image the clerk picked, before it is uploaded.
final class PickedItemImage {
  const PickedItemImage({required this.bytes, required this.contentType});

  final Uint8List bytes;

  /// One of [itemImageContentTypes], or null when the bytes match none.
  final String? contentType;
}

/// The gallery picker the item form calls; a test overrides the provider.
typedef ItemImagePick = Future<PickedItemImage?> Function();

final itemImagePickerProvider = Provider<ItemImagePick>((ref) => pickItemImageFromGallery);

/// Opens the system gallery, downsizes a very large photo, and returns its
/// bytes with the content type read from the file signature.
Future<PickedItemImage?> pickItemImageFromGallery() async {
  final XFile? file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 85,
  );
  if (file == null) return null;
  final Uint8List bytes = await file.readAsBytes();
  return PickedItemImage(bytes: bytes, contentType: detectItemImageContentType(bytes));
}
