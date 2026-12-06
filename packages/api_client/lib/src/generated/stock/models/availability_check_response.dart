import 'availability_check_response_lines_item.dart';

class AvailabilityCheckResponse {
  const AvailabilityCheckResponse({required this.lines, required this.allSufficient});

  factory AvailabilityCheckResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return AvailabilityCheckResponse(
      lines: (json["lines"] as List<Object?>)
          .map((item) => AvailabilityCheckResponseLinesItem.fromJson(item as Map<String, Object?>))
          .toList(),
      allSufficient: json["allSufficient"] as bool,
    );
  }

  final List<AvailabilityCheckResponseLinesItem> lines;

  final bool allSufficient;

  static const _knownKeys = <String>{"lines", "allSufficient"};

  Map<String, Object?> toJson() => {
    "lines": this.lines.map((item) => item.toJson()).toList(),
    "allSufficient": this.allSufficient,
  };
}
