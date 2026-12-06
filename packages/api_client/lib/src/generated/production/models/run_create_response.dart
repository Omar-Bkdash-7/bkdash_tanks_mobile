import 'run_create_response_run.dart';

class RunCreateResponse {
  const RunCreateResponse({required this.run});

  factory RunCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return RunCreateResponse(
      run: RunCreateResponseRun.fromJson(json["run"] as Map<String, Object?>),
    );
  }

  final RunCreateResponseRun run;

  static const _knownKeys = <String>{"run"};

  Map<String, Object?> toJson() => {"run": this.run.toJson()};
}
