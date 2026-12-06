import 'fuel_create_response_log.dart';

class FuelCreateResponse {
  const FuelCreateResponse({required this.log});

  factory FuelCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FuelCreateResponse(
      log: FuelCreateResponseLog.fromJson(json["log"] as Map<String, Object?>),
    );
  }

  final FuelCreateResponseLog log;

  static const _knownKeys = <String>{"log"};

  Map<String, Object?> toJson() => {"log": this.log.toJson()};
}
