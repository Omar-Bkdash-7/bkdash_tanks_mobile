import 'worker_create_response_worker.dart';

class WorkerCreateResponse {
  const WorkerCreateResponse({required this.worker});

  factory WorkerCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return WorkerCreateResponse(
      worker: WorkerCreateResponseWorker.fromJson(json["worker"] as Map<String, Object?>),
    );
  }

  final WorkerCreateResponseWorker worker;

  static const _knownKeys = <String>{"worker"};

  Map<String, Object?> toJson() => {"worker": this.worker.toJson()};
}
