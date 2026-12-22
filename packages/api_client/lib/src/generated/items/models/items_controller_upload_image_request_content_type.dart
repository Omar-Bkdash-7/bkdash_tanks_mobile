enum ItemsControllerUploadImageRequestContentTypeValue {
  imageJpeg("image/jpeg"),
  imagePng("image/png"),
  imageWebp("image/webp");

  const ItemsControllerUploadImageRequestContentTypeValue(this.value);
  final String value;
}

sealed class ItemsControllerUploadImageRequestContentType {
  const ItemsControllerUploadImageRequestContentType();
  static const imageJpeg = ItemsControllerUploadImageRequestContentTypeKnown(
    ItemsControllerUploadImageRequestContentTypeValue.imageJpeg,
  );
  static const imagePng = ItemsControllerUploadImageRequestContentTypeKnown(
    ItemsControllerUploadImageRequestContentTypeValue.imagePng,
  );
  static const imageWebp = ItemsControllerUploadImageRequestContentTypeKnown(
    ItemsControllerUploadImageRequestContentTypeValue.imageWebp,
  );
  factory ItemsControllerUploadImageRequestContentType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "ItemsControllerUploadImageRequestContentType");
    }
    for (final value in ItemsControllerUploadImageRequestContentTypeValue.values) {
      if (value.value == json) return ItemsControllerUploadImageRequestContentTypeKnown(value);
    }
    return ItemsControllerUploadImageRequestContentTypeUnknown(json);
  }
  String toJson();
}

final class ItemsControllerUploadImageRequestContentTypeKnown
    extends ItemsControllerUploadImageRequestContentType {
  const ItemsControllerUploadImageRequestContentTypeKnown(this.value);
  final ItemsControllerUploadImageRequestContentTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerUploadImageRequestContentTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(ItemsControllerUploadImageRequestContentTypeKnown, value);
}

final class ItemsControllerUploadImageRequestContentTypeUnknown
    extends ItemsControllerUploadImageRequestContentType {
  const ItemsControllerUploadImageRequestContentTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is ItemsControllerUploadImageRequestContentTypeUnknown && other.rawValue == rawValue;
  @override
  int get hashCode => Object.hash(ItemsControllerUploadImageRequestContentTypeUnknown, rawValue);
}
