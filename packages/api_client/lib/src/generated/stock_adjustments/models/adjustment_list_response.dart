import 'adjustment_list_response_adjustments_item.dart';

class AdjustmentListResponse {
  const AdjustmentListResponse({
    required this.adjustments,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory AdjustmentListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AdjustmentListResponse(
      adjustments: (json["adjustments"] as List<Object?>)
          .map(
            (item) => AdjustmentListResponseAdjustmentsItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<AdjustmentListResponseAdjustmentsItem> adjustments;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"adjustments", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "adjustments": this.adjustments.map((item) => item.toJson()).toList(),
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
