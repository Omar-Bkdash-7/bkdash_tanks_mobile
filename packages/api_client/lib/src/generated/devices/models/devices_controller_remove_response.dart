class DevicesControllerRemoveResponse {
  const DevicesControllerRemoveResponse({
    required this.removed,
    this.additionalProperties = const {},
  });

  factory DevicesControllerRemoveResponse.fromJson(Map<String, Object?> json) =>
      DevicesControllerRemoveResponse(
        removed: json["removed"] as bool,
        additionalProperties: {
          for (final entry in json.entries)
            if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
        },
      );

  final bool removed;

  static const _knownKeys = <String>{"removed"};

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries)
      if (!_knownKeys.contains(entry.key)) entry.key: entry.value,
    "removed": this.removed,
  };
}
