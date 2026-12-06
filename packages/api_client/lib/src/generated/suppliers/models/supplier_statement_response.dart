import 'supplier_statement_response_entries_item.dart';

class SupplierStatementResponse {
  const SupplierStatementResponse({
    required this.supplierId,
    required this.supplierName,
    required this.currency,
    required this.openingBalance,
    required this.entries,
    required this.closingBalance,
  });

  factory SupplierStatementResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SupplierStatementResponse(
      supplierId: json["supplierId"] as String,
      supplierName: json["supplierName"] as String,
      currency: json["currency"] as String,
      openingBalance: json["openingBalance"] as String,
      entries: (json["entries"] as List<Object?>)
          .map(
            (item) => SupplierStatementResponseEntriesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      closingBalance: json["closingBalance"] as String,
    );
  }

  final String supplierId;

  final String supplierName;

  final String currency;

  final String openingBalance;

  final List<SupplierStatementResponseEntriesItem> entries;

  final String closingBalance;

  static const _knownKeys = <String>{
    "supplierId",
    "supplierName",
    "currency",
    "openingBalance",
    "entries",
    "closingBalance",
  };

  Map<String, Object?> toJson() => {
    "supplierId": this.supplierId,
    "supplierName": this.supplierName,
    "currency": this.currency,
    "openingBalance": this.openingBalance,
    "entries": this.entries.map((item) => item.toJson()).toList(),
    "closingBalance": this.closingBalance,
  };
}
