enum OpenApiExampleDirection { request, response, schema }

final class OpenApiExampleFixture {
  const OpenApiExampleFixture({
    required this.operationId,
    required this.source,
    required this.direction,
    required this.schema,
    required this.dtoName,
    required this.payload,
    required this.decode,
  });

  final String? operationId;
  final String source;
  final OpenApiExampleDirection direction;
  final String schema;
  final String dtoName;
  final Map<String, Object?> payload;
  final Object Function(Map<String, Object?> json) decode;
}
