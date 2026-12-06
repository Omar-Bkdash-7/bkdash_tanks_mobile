import 'stock_adjustments_controller_update_request_lines_item.dart';

class StockAdjustmentsControllerUpdateRequest {
  const StockAdjustmentsControllerUpdateRequest({
    this.expectedVersion,
    this.businessDate,
    this.reason,
    this.lines,
  });

  factory StockAdjustmentsControllerUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return StockAdjustmentsControllerUpdateRequest(
      expectedVersion: json.containsKey("expectedVersion")
          ? _readJsonInteger(json["expectedVersion"])
          : null,
      businessDate: json.containsKey("businessDate") ? json["businessDate"] as String : null,
      reason: json.containsKey("reason") ? json["reason"] as String : null,
      lines: json.containsKey("lines")
          ? (json["lines"] as List<Object?>)
                .map(
                  (item) => StockAdjustmentsControllerUpdateRequestLinesItem.fromJson(
                    item as Map<String, Object?>,
                  ),
                )
                .toList()
          : null,
    );
  }

  final int? expectedVersion;

  final String? businessDate;

  final String? reason;

  final List<StockAdjustmentsControllerUpdateRequestLinesItem>? lines;

  static const _knownKeys = <String>{"expectedVersion", "businessDate", "reason", "lines"};

  Map<String, Object?> toJson() => {
    if (this.expectedVersion != null) "expectedVersion": this.expectedVersion,
    if (this.businessDate != null) "businessDate": this.businessDate,
    if (this.reason != null) "reason": this.reason,
    if (this.lines != null) "lines": this.lines?.map((item) => item.toJson()).toList(),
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
