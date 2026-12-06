import 'bom_create_response_bom.dart';

class BomCreateResponse {
  const BomCreateResponse({required this.bom});

  factory BomCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return BomCreateResponse(
      bom: BomCreateResponseBom.fromJson(json["bom"] as Map<String, Object?>),
    );
  }

  final BomCreateResponseBom bom;

  static const _knownKeys = <String>{"bom"};

  Map<String, Object?> toJson() => {"bom": this.bom.toJson()};
}
