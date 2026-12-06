import 'sales_opening_balance_response_entry.dart';

class SalesOpeningBalanceResponse {
  const SalesOpeningBalanceResponse({required this.entry});

  factory SalesOpeningBalanceResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesOpeningBalanceResponse(
      entry: SalesOpeningBalanceResponseEntry.fromJson(json["entry"] as Map<String, Object?>),
    );
  }

  final SalesOpeningBalanceResponseEntry entry;

  static const _knownKeys = <String>{"entry"};

  Map<String, Object?> toJson() => {"entry": this.entry.toJson()};
}
