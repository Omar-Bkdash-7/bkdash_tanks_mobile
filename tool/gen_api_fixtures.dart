import 'dart:convert';
import 'dart:io';

const String _contractPath = 'contracts/openapi.json';
const String _generatedClientDirectory = 'packages/api_client/lib/src/generated';
const String _outputPath = 'packages/testing/lib/src/fixtures/openapi_examples.g.dart';

enum _Direction { request, response, schema }

void main(List<String> args) {
  final bool check = args.contains('--check');
  final Map<String, Object?> document = _readObject(File(_contractPath));
  final Set<String> classes = _generatedClassNames(Directory(_generatedClientDirectory));
  final List<String> problems = <String>[];
  final List<_Example> examples = _collectExamples(document, classes, problems);
  if (problems.isNotEmpty) {
    stderr.writeln('OpenAPI fixtures failed: ${problems.length} problem(s)');
    for (final String problem in problems) {
      stderr.writeln('  - $problem');
    }
    exitCode = 1;
    return;
  }

  examples.sort((_Example a, _Example b) => a.source.compareTo(b.source));
  final String content = _format(_render(examples));
  final File output = File(_outputPath);

  if (check) {
    if (!output.existsSync()) {
      stderr.writeln('OpenAPI fixtures check FAILED: missing ${output.path}');
      exitCode = 1;
      return;
    }
    if (output.readAsStringSync() != content) {
      stderr.writeln('OpenAPI fixtures check FAILED: ${output.path} is stale');
      stderr.writeln('Run dart run tool/gen_api_fixtures.dart and commit the result.');
      exitCode = 1;
      return;
    }
    stdout.writeln('OpenAPI fixtures check OK: ${examples.length} examples.');
    return;
  }

  output.parent.createSync(recursive: true);
  output.writeAsStringSync(content, flush: true);
  stdout.writeln('OpenAPI fixtures regenerated: ${examples.length} examples.');
}

List<_Example> _collectExamples(
  Map<String, Object?> document,
  Set<String> classes,
  List<String> problems,
) {
  final List<_Example> examples = <_Example>[];
  final Object? pathsValue = document['paths'];
  if (pathsValue is! Map<String, Object?>) {
    problems.add('paths is not an object');
    return examples;
  }

  for (final MapEntry<String, Object?> pathEntry in pathsValue.entries) {
    final String path = pathEntry.key;
    final Object? methodsValue = pathEntry.value;
    if (methodsValue is! Map<String, Object?>) {
      problems.add('paths.$path is not an object');
      continue;
    }
    for (final MapEntry<String, Object?> methodEntry in methodsValue.entries) {
      final String method = methodEntry.key.toLowerCase();
      if (!_httpMethods.contains(method)) {
        continue;
      }
      final Object? operationValue = methodEntry.value;
      if (operationValue is! Map<String, Object?>) {
        problems.add('paths.$path.$method is not an object');
        continue;
      }
      final String? operationId = operationValue['operationId'] as String?;
      if (operationId == null || operationId.isEmpty) {
        problems.add('$method $path has no operationId');
        continue;
      }
      final Object? requestBodyValue = operationValue['requestBody'];
      if (requestBodyValue is Map<String, Object?>) {
        _collectMedia(
          requestBodyValue['content'],
          examples: examples,
          classes: classes,
          problems: problems,
          operationId: operationId,
          direction: _Direction.request,
          sourcePrefix: '${method.toUpperCase()} $path request',
        );
      }
      final Object? responsesValue = operationValue['responses'];
      if (responsesValue is Map<String, Object?>) {
        for (final MapEntry<String, Object?> responseEntry in responsesValue.entries) {
          final Object? responseValue = responseEntry.value;
          if (responseValue is! Map<String, Object?>) {
            continue;
          }
          _collectMedia(
            responseValue['content'],
            examples: examples,
            classes: classes,
            problems: problems,
            operationId: operationId,
            direction: _Direction.response,
            status: responseEntry.key,
            sourcePrefix: '${method.toUpperCase()} $path response ${responseEntry.key}',
          );
        }
      }
    }
  }

  final Object? componentsValue = document['components'];
  final Object? schemasValue = componentsValue is Map<String, Object?>
      ? componentsValue['schemas']
      : null;
  if (schemasValue is Map<String, Object?>) {
    for (final MapEntry<String, Object?> schemaEntry in schemasValue.entries) {
      final Object? schemaValue = schemaEntry.value;
      if (schemaValue is! Map<String, Object?>) {
        continue;
      }
      final List<(String?, Object?)> payloads = _schemaPayloads(schemaValue, problems);
      for (final (String? name, Object? payload) in payloads) {
        if (payload is! Map<String, Object?>) {
          problems.add('components.schemas.${schemaEntry.key} example is not an object');
          continue;
        }
        _addExample(
          examples: examples,
          classes: classes,
          problems: problems,
          operationId: null,
          direction: _Direction.schema,
          schemaName: schemaEntry.key,
          exampleName: name,
          payload: payload,
          source: 'components.schemas.${schemaEntry.key} example${name == null ? '' : ' "$name"'}',
        );
      }
    }
  }

  return examples;
}

void _collectMedia(
  Object? contentValue, {
  required List<_Example> examples,
  required Set<String> classes,
  required List<String> problems,
  required String operationId,
  required _Direction direction,
  required String sourcePrefix,
  String? status,
}) {
  if (contentValue is! Map<String, Object?>) {
    return;
  }
  final Object? mediaValue = contentValue['application/json'];
  if (mediaValue is! Map<String, Object?>) {
    return;
  }
  final bool hasExample = mediaValue.containsKey('example');
  final Object? examplesValue = mediaValue['examples'];
  final bool hasExamples = examplesValue is Map<String, Object?> && examplesValue.isNotEmpty;
  if (!hasExample && !hasExamples) {
    return;
  }

  final Object? schemaValue = mediaValue['schema'];
  final Object? refValue = schemaValue is Map<String, Object?> ? schemaValue[r'$ref'] : null;
  if (refValue is! String) {
    problems.add('$sourcePrefix example has no component schema');
    return;
  }
  final String schemaName = _componentName(refValue);
  if (schemaName.isEmpty) {
    problems.add('$sourcePrefix has an unsupported schema reference $refValue');
    return;
  }

  final List<(String?, Object?)> payloads = <(String?, Object?)>[];
  if (hasExample) {
    payloads.add((null, mediaValue['example']));
  }
  if (examplesValue is Map<String, Object?>) {
    for (final MapEntry<String, Object?> exampleEntry in examplesValue.entries) {
      final Object? exampleValue = exampleEntry.value;
      if (exampleValue is Map<String, Object?> && exampleValue.containsKey('value')) {
        payloads.add((exampleEntry.key, exampleValue['value']));
      } else {
        problems.add('$sourcePrefix example "${exampleEntry.key}" has no value object');
      }
    }
  }

  for (final (String? name, Object? payload) in payloads) {
    if (payload is! Map<String, Object?>) {
      problems.add('$sourcePrefix example${name == null ? '' : ' "$name"'} is not an object');
      continue;
    }
    _addExample(
      examples: examples,
      classes: classes,
      problems: problems,
      operationId: operationId,
      direction: direction,
      schemaName: schemaName,
      exampleName: name,
      payload: payload,
      status: status,
      source: '$sourcePrefix example${name == null ? '' : ' "$name"'}',
    );
  }
}

void _addExample({
  required List<_Example> examples,
  required Set<String> classes,
  required List<String> problems,
  required String? operationId,
  required _Direction direction,
  required String schemaName,
  required String? exampleName,
  required Map<String, Object?> payload,
  required String source,
  String? status,
}) {
  final String dtoName = _dartClassName(schemaName);
  if (!classes.contains(dtoName)) {
    problems.add('$source maps to $dtoName, which the generated client does not define');
    return;
  }
  final String baseName = switch (direction) {
    _Direction.request => '${_camel(operationId!)}Request',
    _Direction.response => '${_camel(operationId!)}Response${status ?? ''}',
    _Direction.schema => '${_lowerCamel(dtoName)}Example',
  };
  final String suffix = exampleName == null ? '' : _pascal(exampleName);
  final String jsonName = '$baseName${suffix}Json';
  if (examples.any((_Example example) => example.jsonName == jsonName)) {
    problems.add('$source produces a duplicate fixture name $jsonName');
    return;
  }
  examples.add(
    _Example(
      operationId: operationId,
      source: source,
      direction: direction,
      schemaName: schemaName,
      dtoName: dtoName,
      jsonName: jsonName,
      payload: payload,
    ),
  );
}

List<(String?, Object?)> _schemaPayloads(Map<String, Object?> schema, List<String> problems) {
  final List<(String?, Object?)> payloads = <(String?, Object?)>[];
  if (schema.containsKey('example')) {
    payloads.add((null, schema['example']));
  }
  final Object? examplesValue = schema['examples'];
  if (examplesValue is Map<String, Object?>) {
    for (final MapEntry<String, Object?> entry in examplesValue.entries) {
      final Object? value = entry.value;
      payloads.add((
        entry.key,
        value is Map<String, Object?> && value.containsKey('value') ? value['value'] : value,
      ));
    }
  } else if (examplesValue is List<Object?>) {
    for (var index = 0; index < examplesValue.length; index++) {
      payloads.add(('${index + 1}', examplesValue[index]));
    }
  } else if (examplesValue != null) {
    problems.add('schema examples is neither a map nor a list');
  }
  return payloads;
}

String _render(List<_Example> examples) {
  final StringBuffer buffer = StringBuffer()
    ..writeln('// Generated by tool/gen_api_fixtures.dart. Do not edit.')
    ..writeln()
    ..writeln("import 'package:bkdash_api_client/bkdash_api_client.dart';")
    ..writeln()
    ..writeln("import 'openapi_example_fixture.dart';")
    ..writeln();

  for (final _Example example in examples) {
    buffer
      ..writeln(
        'const Map<String, Object?> ${example.jsonName} = ${_jsonLiteral(example.payload)};',
      )
      ..writeln()
      ..writeln('${example.dtoName} get ${example.getterName} =>')
      ..writeln('    ${example.dtoName}.fromJson(${example.jsonName});')
      ..writeln();
  }

  buffer.writeln(
    'final List<OpenApiExampleFixture> openApiExampleFixtures = <OpenApiExampleFixture>[',
  );
  for (final _Example example in examples) {
    buffer
      ..writeln('  OpenApiExampleFixture(')
      ..writeln(
        '    operationId: ${example.operationId == null ? 'null' : _dartString(example.operationId!)},',
      )
      ..writeln('    source: ${_dartString(example.source)},')
      ..writeln('    direction: OpenApiExampleDirection.${example.direction.name},')
      ..writeln('    schema: ${_dartString(example.schemaName)},')
      ..writeln('    dtoName: ${_dartString(example.dtoName)},')
      ..writeln('    payload: ${example.jsonName},')
      ..writeln('    decode: ${example.dtoName}.fromJson,')
      ..writeln('  ),');
  }
  buffer.writeln('];');
  return buffer.toString();
}

String _format(String content) {
  final Directory tempDirectory = Directory('.dart_tool')..createSync(recursive: true);
  final File tempFile = File('${tempDirectory.path}/openapi_examples_$pid.g.dart');
  try {
    tempFile.writeAsStringSync(content, flush: true);
    final ProcessResult result = Process.runSync(Platform.resolvedExecutable, <String>[
      'format',
      tempFile.path,
    ]);
    if (result.exitCode != 0) {
      stderr.writeln('dart format failed: ${result.stderr}');
      exit(1);
    }
    return tempFile.readAsStringSync();
  } finally {
    if (tempFile.existsSync()) {
      tempFile.deleteSync();
    }
  }
}

Set<String> _generatedClassNames(Directory directory) {
  final Set<String> names = <String>{};
  if (!directory.existsSync()) {
    stderr.writeln('missing generated client at ${directory.path}');
    exit(66);
  }
  final RegExp declaration = RegExp(
    r'^(?:sealed\s+|abstract\s+|final\s+)?class\s+([A-Za-z_]\w*)',
    multiLine: true,
  );
  for (final FileSystemEntity entity in directory.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) {
      continue;
    }
    for (final RegExpMatch match in declaration.allMatches(entity.readAsStringSync())) {
      names.add(match.group(1)!);
    }
  }
  return names;
}

String _componentName(String ref) {
  const String prefix = '#/components/schemas/';
  if (!ref.startsWith(prefix)) {
    return '';
  }
  return Uri.decodeComponent(
    ref.substring(prefix.length).replaceAll('~1', '/').replaceAll('~0', '~'),
  );
}

String _dartClassName(String schemaName) => _pascal(schemaName);

String _pascal(String value) {
  final StringBuffer buffer = StringBuffer();
  for (final String part in value.split(RegExp(r'[^A-Za-z0-9]+'))) {
    if (part.isEmpty) {
      continue;
    }
    buffer
      ..write(part[0].toUpperCase())
      ..write(part.substring(1));
  }
  return buffer.toString();
}

String _camel(String value) => _lowerCamel(_pascal(value));

String _lowerCamel(String value) {
  if (value.isEmpty) {
    return value;
  }
  return value[0].toLowerCase() + value.substring(1);
}

String _dartString(String value) => jsonEncode(value).replaceAll(r'$', r'\$');

String _jsonLiteral(Object? value) =>
    JsonEncoder.withIndent('  ').convert(value).replaceAll(r'$', r'\$');

Map<String, Object?> _readObject(File file) {
  final Object? decoded = jsonDecode(file.readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    stderr.writeln('${file.path} is not a JSON object');
    exit(66);
  }
  return decoded;
}

final class _Example {
  _Example({
    required this.operationId,
    required this.source,
    required this.direction,
    required this.schemaName,
    required this.dtoName,
    required this.jsonName,
    required this.payload,
  });

  final String? operationId;
  final String source;
  final _Direction direction;
  final String schemaName;
  final String dtoName;
  final String jsonName;
  final Map<String, Object?> payload;

  String get getterName => jsonName.substring(0, jsonName.length - 'Json'.length);
}

const Set<String> _httpMethods = {'get', 'post', 'put', 'patch', 'delete', 'head', 'options'};
