import 'worker_rate_add_response_rate.dart';

class WorkerRateAddResponse {
  const WorkerRateAddResponse({required this.rate});

  factory WorkerRateAddResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return WorkerRateAddResponse(
      rate: WorkerRateAddResponseRate.fromJson(json["rate"] as Map<String, Object?>),
    );
  }

  final WorkerRateAddResponseRate rate;

  static const _knownKeys = <String>{"rate"};

  Map<String, Object?> toJson() => {"rate": this.rate.toJson()};
}
