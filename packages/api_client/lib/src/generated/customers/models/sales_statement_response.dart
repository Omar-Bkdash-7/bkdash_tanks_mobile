import 'sales_statement_response_entries_item.dart';
import 'sales_statement_response_format.dart';

class SalesStatementResponse {
  const SalesStatementResponse({
    required this.customerId,
    required this.customerName,
    required this.currency,
    required this.openingBalance,
    required this.entries,
    required this.closingBalance,
    required this.format,
    required this.csv,
    required this.nextCursor,
  });

  factory SalesStatementResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("csv")) {
      throw ArgumentError("Missing required property: csv");
    }
    if (!json.containsKey("nextCursor")) {
      throw ArgumentError("Missing required property: nextCursor");
    }
    return SalesStatementResponse(
      customerId: json["customerId"] as String,
      customerName: json["customerName"] as String,
      currency: json["currency"] as String,
      openingBalance: json["openingBalance"] as String,
      entries: (json["entries"] as List<Object?>)
          .map((item) => SalesStatementResponseEntriesItem.fromJson(item as Map<String, Object?>))
          .toList(),
      closingBalance: json["closingBalance"] as String,
      format: SalesStatementResponseFormat.fromJson(json["format"]),
      csv: json["csv"] as String?,
      nextCursor: json["nextCursor"] as String?,
    );
  }

  final String customerId;

  final String customerName;

  final String currency;

  final String openingBalance;

  final List<SalesStatementResponseEntriesItem> entries;

  final String closingBalance;

  final SalesStatementResponseFormat format;

  final String? csv;

  final String? nextCursor;

  static const _knownKeys = <String>{
    "customerId",
    "customerName",
    "currency",
    "openingBalance",
    "entries",
    "closingBalance",
    "format",
    "csv",
    "nextCursor",
  };

  Map<String, Object?> toJson() => {
    "customerId": this.customerId,
    "customerName": this.customerName,
    "currency": this.currency,
    "openingBalance": this.openingBalance,
    "entries": this.entries.map((item) => item.toJson()).toList(),
    "closingBalance": this.closingBalance,
    "format": this.format.toJson(),
    "csv": this.csv,
    "nextCursor": this.nextCursor,
  };
}
