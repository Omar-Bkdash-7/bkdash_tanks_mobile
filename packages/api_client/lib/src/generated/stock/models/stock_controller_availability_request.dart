import 'stock_controller_availability_request_lines_item.dart';

class StockControllerAvailabilityRequest {
  const StockControllerAvailabilityRequest({required this.lines});

  factory StockControllerAvailabilityRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return StockControllerAvailabilityRequest(
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) =>
                StockControllerAvailabilityRequestLinesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
    );
  }

  final List<StockControllerAvailabilityRequestLinesItem> lines;

  static const _knownKeys = <String>{"lines"};

  Map<String, Object?> toJson() => {"lines": this.lines.map((item) => item.toJson()).toList()};
}
