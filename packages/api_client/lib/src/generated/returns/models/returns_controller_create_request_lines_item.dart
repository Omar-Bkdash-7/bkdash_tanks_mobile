import 'returns_controller_create_request_lines_item_condition.dart';

class ReturnsControllerCreateRequestLinesItem {
  const ReturnsControllerCreateRequestLinesItem({
    required this.invoiceLineId,
    required this.quantity,
    required this.condition,
  });

  factory ReturnsControllerCreateRequestLinesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ReturnsControllerCreateRequestLinesItem(
      invoiceLineId: json["invoiceLineId"] as String,
      quantity: json["quantity"] as String,
      condition: ReturnsControllerCreateRequestLinesItemCondition.fromJson(json["condition"]),
    );
  }

  final String invoiceLineId;

  final String quantity;

  final ReturnsControllerCreateRequestLinesItemCondition condition;

  static const _knownKeys = <String>{"invoiceLineId", "quantity", "condition"};

  Map<String, Object?> toJson() => {
    "invoiceLineId": this.invoiceLineId,
    "quantity": this.quantity,
    "condition": this.condition.toJson(),
  };
}
