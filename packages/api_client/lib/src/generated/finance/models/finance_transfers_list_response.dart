import 'finance_transfers_list_response_transfers_item.dart';

class FinanceTransfersListResponse {
  const FinanceTransfersListResponse({
    required this.transfers,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory FinanceTransfersListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceTransfersListResponse(
      transfers: (json["transfers"] as List<Object?>)
          .map(
            (item) =>
                FinanceTransfersListResponseTransfersItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<FinanceTransfersListResponseTransfersItem> transfers;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"transfers", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "transfers": this.transfers.map((item) => item.toJson()).toList(),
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
