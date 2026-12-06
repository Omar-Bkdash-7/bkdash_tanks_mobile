import 'wage_adjustment_create_response_adjustment.dart';

class WageAdjustmentCreateResponse {
  const WageAdjustmentCreateResponse({required this.adjustment});

  factory WageAdjustmentCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return WageAdjustmentCreateResponse(
      adjustment: WageAdjustmentCreateResponseAdjustment.fromJson(
        json["adjustment"] as Map<String, Object?>,
      ),
    );
  }

  final WageAdjustmentCreateResponseAdjustment adjustment;

  static const _knownKeys = <String>{"adjustment"};

  Map<String, Object?> toJson() => {"adjustment": this.adjustment.toJson()};
}
