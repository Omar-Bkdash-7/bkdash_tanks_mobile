import 'returns_controller_create_request_lines_item.dart';

class ReturnsControllerCreateRequest {
  const ReturnsControllerCreateRequest({
    required this.invoiceId,
    required this.reason,
    this.returnDate,
    required this.lines,
  });

  factory ReturnsControllerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ReturnsControllerCreateRequest(
      invoiceId: json["invoiceId"] as String,
      reason: json["reason"] as String,
      returnDate: json.containsKey("returnDate") ? json["returnDate"] as String : null,
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) =>
                ReturnsControllerCreateRequestLinesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
    );
  }

  final String invoiceId;

  final String reason;

  final String? returnDate;

  final List<ReturnsControllerCreateRequestLinesItem> lines;

  static const _knownKeys = <String>{"invoiceId", "reason", "returnDate", "lines"};

  Map<String, Object?> toJson() => {
    "invoiceId": this.invoiceId,
    "reason": this.reason,
    if (this.returnDate != null) "returnDate": this.returnDate,
    "lines": this.lines.map((item) => item.toJson()).toList(),
  };
}
