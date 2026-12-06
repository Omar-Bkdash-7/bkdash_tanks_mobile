import 'adjustment_create_response_adjustment.dart';

class AdjustmentCreateResponse {
  const AdjustmentCreateResponse({required this.adjustment});

  factory AdjustmentCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AdjustmentCreateResponse(
      adjustment: AdjustmentCreateResponseAdjustment.fromJson(
        json["adjustment"] as Map<String, Object?>,
      ),
    );
  }

  final AdjustmentCreateResponseAdjustment adjustment;

  static const _knownKeys = <String>{"adjustment"};

  Map<String, Object?> toJson() => {"adjustment": this.adjustment.toJson()};
}
