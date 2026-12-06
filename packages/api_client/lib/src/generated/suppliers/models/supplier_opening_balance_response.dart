import 'supplier_opening_balance_response_entry.dart';

class SupplierOpeningBalanceResponse {
  const SupplierOpeningBalanceResponse({required this.entry});

  factory SupplierOpeningBalanceResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SupplierOpeningBalanceResponse(
      entry: SupplierOpeningBalanceResponseEntry.fromJson(json["entry"] as Map<String, Object?>),
    );
  }

  final SupplierOpeningBalanceResponseEntry entry;

  static const _knownKeys = <String>{"entry"};

  Map<String, Object?> toJson() => {"entry": this.entry.toJson()};
}
