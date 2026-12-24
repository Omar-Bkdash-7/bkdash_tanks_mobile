enum CategoriesControllerUploadImageRequestContentTypeValue {
  imageJpeg("image/jpeg"),
  imagePng("image/png"),
  imageWebp("image/webp");

  const CategoriesControllerUploadImageRequestContentTypeValue(this.value);
  final String value;
}

sealed class CategoriesControllerUploadImageRequestContentType {
  const CategoriesControllerUploadImageRequestContentType();
  static const imageJpeg = CategoriesControllerUploadImageRequestContentTypeKnown(
    CategoriesControllerUploadImageRequestContentTypeValue.imageJpeg,
  );
  static const imagePng = CategoriesControllerUploadImageRequestContentTypeKnown(
    CategoriesControllerUploadImageRequestContentTypeValue.imagePng,
  );
  static const imageWebp = CategoriesControllerUploadImageRequestContentTypeKnown(
    CategoriesControllerUploadImageRequestContentTypeValue.imageWebp,
  );
  factory CategoriesControllerUploadImageRequestContentType.fromJson(Object? json) {
    if (!(json is String)) {
      throw ArgumentError.value(json, "CategoriesControllerUploadImageRequestContentType");
    }
    for (final value in CategoriesControllerUploadImageRequestContentTypeValue.values) {
      if (value.value == json) return CategoriesControllerUploadImageRequestContentTypeKnown(value);
    }
    return CategoriesControllerUploadImageRequestContentTypeUnknown(json);
  }
  String toJson();
}

final class CategoriesControllerUploadImageRequestContentTypeKnown
    extends CategoriesControllerUploadImageRequestContentType {
  const CategoriesControllerUploadImageRequestContentTypeKnown(this.value);
  final CategoriesControllerUploadImageRequestContentTypeValue value;
  @override
  String toJson() => value.value;
  @override
  bool operator ==(Object other) =>
      other is CategoriesControllerUploadImageRequestContentTypeKnown && other.value == value;
  @override
  int get hashCode => Object.hash(CategoriesControllerUploadImageRequestContentTypeKnown, value);
}

final class CategoriesControllerUploadImageRequestContentTypeUnknown
    extends CategoriesControllerUploadImageRequestContentType {
  const CategoriesControllerUploadImageRequestContentTypeUnknown(this.rawValue);
  final String rawValue;
  @override
  String toJson() => rawValue;
  @override
  bool operator ==(Object other) =>
      other is CategoriesControllerUploadImageRequestContentTypeUnknown &&
      other.rawValue == rawValue;
  @override
  int get hashCode =>
      Object.hash(CategoriesControllerUploadImageRequestContentTypeUnknown, rawValue);
}
