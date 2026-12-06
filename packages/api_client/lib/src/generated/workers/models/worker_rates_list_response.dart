import 'worker_rates_list_response_rates_item.dart';

class WorkerRatesListResponse {
  const WorkerRatesListResponse({required this.rates});

  factory WorkerRatesListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return WorkerRatesListResponse(
      rates: (json["rates"] as List<Object?>)
          .map((item) => WorkerRatesListResponseRatesItem.fromJson(item as Map<String, Object?>))
          .toList(),
    );
  }

  final List<WorkerRatesListResponseRatesItem> rates;

  static const _knownKeys = <String>{"rates"};

  Map<String, Object?> toJson() => {"rates": this.rates.map((item) => item.toJson()).toList()};
}
