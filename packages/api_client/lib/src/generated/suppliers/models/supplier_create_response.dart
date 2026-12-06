import 'supplier_create_response_supplier.dart';

class SupplierCreateResponse {
  const SupplierCreateResponse({required this.supplier});

  factory SupplierCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SupplierCreateResponse(
      supplier: SupplierCreateResponseSupplier.fromJson(json["supplier"] as Map<String, Object?>),
    );
  }

  final SupplierCreateResponseSupplier supplier;

  static const _knownKeys = <String>{"supplier"};

  Map<String, Object?> toJson() => {"supplier": this.supplier.toJson()};
}
