import 'purchase_invoices_list_response_invoices_item.dart';

class PurchaseInvoicesListResponse {
  const PurchaseInvoicesListResponse({
    required this.invoices,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory PurchaseInvoicesListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PurchaseInvoicesListResponse(
      invoices: (json["invoices"] as List<Object?>)
          .map(
            (item) =>
                PurchaseInvoicesListResponseInvoicesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<PurchaseInvoicesListResponseInvoicesItem> invoices;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"invoices", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "invoices": this.invoices.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
