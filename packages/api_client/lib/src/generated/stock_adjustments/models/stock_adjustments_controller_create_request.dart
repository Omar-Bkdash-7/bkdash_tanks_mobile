import 'stock_adjustments_controller_create_request_lines_item.dart';
import 'stock_adjustments_controller_create_request_type.dart';

class StockAdjustmentsControllerCreateRequest {
  const StockAdjustmentsControllerCreateRequest({
    required this.type,
    required this.businessDate,
    this.reason,
    required this.lines,
  });

  factory StockAdjustmentsControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return StockAdjustmentsControllerCreateRequest(
      type: StockAdjustmentsControllerCreateRequestType.fromJson(json["type"]),
      businessDate: json["businessDate"] as String,
      reason: json.containsKey("reason") ? json["reason"] as String : null,
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) => StockAdjustmentsControllerCreateRequestLinesItem.fromJson(
              item as Map<String, Object?>,
            ),
          )
          .toList(),
    );
  }

  final StockAdjustmentsControllerCreateRequestType type;

  final String businessDate;

  final String? reason;

  final List<StockAdjustmentsControllerCreateRequestLinesItem> lines;

  static const _knownKeys = <String>{"type", "businessDate", "reason", "lines"};

  Map<String, Object?> toJson() => {
    "type": this.type.toJson(),
    "businessDate": this.businessDate,
    if (this.reason != null) "reason": this.reason,
    "lines": this.lines.map((item) => item.toJson()).toList(),
  };
}
