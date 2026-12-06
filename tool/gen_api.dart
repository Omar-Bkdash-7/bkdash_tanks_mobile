import 'dart:convert';
import 'dart:io';

import 'package:swagger_parser/swagger_parser.dart';

const String _contractPath = 'contracts/openapi.json';
const String _outputDirectory = 'packages/api_client/lib/src/generated';

const GenerationConfig _config = GenerationConfig(
  rootApiClassName: 'BkdashApi',
  httpClient: HttpClientBackend.dio,
  serializer: DtoSerializer.plain,
  responseMode: ResponseMode.firstSuccess,
  unknownEnumValues: UnknownValueMode.preserve,
  unknownDiscriminatorValues: UnknownValueMode.preserve,
  unmatchedUnionValues: UnknownValueMode.preserve,
  generateDocs: true,
  pageWidth: 100,
);

const List<({String method, String path, String name, String? format})> _queryParameterOverrides = [
  (method: 'GET', path: '/v1/exchange-rates/history', name: 'cursor', format: null),
  (method: 'GET', path: '/v1/exchange-rates/history', name: 'to', format: 'date-time'),
  (method: 'GET', path: '/v1/exchange-rates/history', name: 'from', format: 'date-time'),
  (method: 'GET', path: '/v1/exchange-rates/history', name: 'currency', format: null),
  (method: 'GET', path: '/v1/me/catalog', name: 'search', format: null),
  (method: 'GET', path: '/v1/me/catalog', name: 'currency', format: null),
  (method: 'GET', path: '/v1/me/orders', name: 'search', format: null),
  (method: 'GET', path: '/v1/me/statement', name: 'to', format: 'date'),
  (method: 'GET', path: '/v1/me/statement', name: 'from', format: 'date'),
  (method: 'GET', path: '/v1/me/statement', name: 'currency', format: null),
  (method: 'GET', path: '/v1/reports/receivables-aging', name: 'customerId', format: 'uuid'),
  (method: 'GET', path: '/v1/reports/receivables-aging', name: 'currency', format: null),
  (method: 'GET', path: '/v1/reports/receivables-aging', name: 'asOf', format: 'date'),
  (method: 'GET', path: '/v1/returns', name: 'to', format: 'date'),
  (method: 'GET', path: '/v1/returns', name: 'from', format: 'date'),
  (method: 'GET', path: '/v1/returns', name: 'invoiceId', format: 'uuid'),
  (method: 'GET', path: '/v1/returns', name: 'customerId', format: 'uuid'),
];

Future<void> main(List<String> args) async {
  final bool check = args.contains('--check');
  final Map<String, Object?> document = _readObject(File(_contractPath));
  final int operationCount = _normalize(document);
  final String sourceText = jsonEncode(document);
  final Uri sourceUri = Uri.file(File(_contractPath).absolute.path);
  final GenerationResult result = await const SwaggerParserRunner().generate(
    SchemaSource.json(sourceText, uri: sourceUri),
    config: _config,
  );

  final List<Diagnostic> blocking = result.diagnostics
      .where((Diagnostic diagnostic) => diagnostic.severity != DiagnosticSeverity.info)
      .toList(growable: false);
  if (blocking.isNotEmpty) {
    for (final Diagnostic diagnostic in blocking) {
      stderr.writeln('${diagnostic.code}: ${diagnostic.message}');
    }
    stderr.writeln(
      'API generation failed: ${blocking.length} diagnostic(s) would leave the client incomplete.',
    );
    exitCode = 1;
    return;
  }

  final Map<String, String> generated = <String, String>{
    for (final GeneratedFile file in result.files) file.relativePath: file.content,
  };
  final Directory output = Directory(_outputDirectory);
  final Map<String, File> existing = _existingDartFiles(output);
  final List<String> expectedPaths = generated.keys.toList()..sort();
  final List<String> problems = <String>[];
  final List<String> stale =
      existing.keys.where((String path) => !generated.containsKey(path)).toList()..sort();

  if (check) {
    for (final String relativePath in expectedPaths) {
      final File file = existing[relativePath] ?? File('${output.path}/$relativePath');
      if (!file.existsSync()) {
        problems.add('missing $relativePath');
        continue;
      }
      if (file.readAsStringSync() != generated[relativePath]) {
        problems.add('changed $relativePath');
      }
    }
    if (stale.isNotEmpty) {
      problems.addAll(stale.map((String path) => 'stale $path'));
    }
    if (problems.isNotEmpty) {
      stderr.writeln('API client check FAILED: ${problems.length} difference(s)');
      for (final String problem in problems) {
        stderr.writeln('  - $problem');
      }
      stderr.writeln('Run bash tool/gen_api.sh and commit the generated client.');
      exitCode = 1;
      return;
    }
    stdout.writeln('API client check OK: $operationCount operations, ${generated.length} files.');
    return;
  }

  output.createSync(recursive: true);
  for (final String relativePath in expectedPaths) {
    final File file = File('${output.path}/$relativePath');
    file.parent.createSync(recursive: true);
    if (!file.existsSync() || file.readAsStringSync() != generated[relativePath]) {
      file.writeAsStringSync(generated[relativePath]!, flush: true);
    }
  }
  for (final String relativePath in stale) {
    existing[relativePath]!.deleteSync();
  }
  _removeEmptyDirectories(output);

  stdout.writeln('API client regenerated: $operationCount operations, ${generated.length} files.');
}

int _normalize(Map<String, Object?> document) {
  final Map<String, Object?> paths = _expectMap(document['paths'], 'paths');
  final Map<String, String?> overrides = <String, String?>{
    for (final override in _queryParameterOverrides)
      _overrideKey(override.method, override.path, override.name): override.format,
  };
  final Set<String> applied = <String>{};
  final List<String> problems = <String>[];
  int operationCount = 0;

  for (final MapEntry<String, Object?> pathEntry in paths.entries) {
    final String path = pathEntry.key;
    final Map<String, Object?> methods = _expectMap(pathEntry.value, 'paths.$path');
    for (final MapEntry<String, Object?> methodEntry in methods.entries) {
      final String method = methodEntry.key.toLowerCase();
      if (!_httpMethods.contains(method)) {
        continue;
      }
      operationCount++;
      final Map<String, Object?> operation = _expectMap(methodEntry.value, 'paths.$path.$method');
      final Object? parameters = operation['parameters'];
      if (parameters == null) {
        continue;
      }
      if (parameters is! List) {
        problems.add('$method $path: parameters is not a list');
        continue;
      }
      for (final Object? rawParameter in parameters) {
        if (rawParameter is! Map<String, Object?>) {
          problems.add('$method $path: parameter is not an object');
          continue;
        }
        if (rawParameter['in'] != 'query') {
          continue;
        }
        final String name = rawParameter['name'] as String? ?? '';
        final Object? rawSchema = rawParameter['schema'];
        if (rawSchema != null && rawSchema is! Map<String, Object?>) {
          problems.add('$method $path: query parameter $name has a non-object schema');
          continue;
        }
        final Map<String, Object?> schema = rawSchema == null
            ? <String, Object?>{}
            : Map<String, Object?>.of(rawSchema as Map<String, Object?>);
        final String key = _overrideKey(method.toUpperCase(), path, name);
        final bool hasOverride = overrides.containsKey(key);
        final bool typed = schema['type'] != null;
        if (typed) {
          if (hasOverride) {
            problems.add('$method $path: override for $name is obsolete');
          }
          continue;
        }
        if (!hasOverride) {
          problems.add('$method $path: query parameter $name has no type');
          continue;
        }
        schema['type'] = 'string';
        final String? format = overrides[key];
        if (format != null) {
          schema['format'] = format;
        }
        rawParameter['schema'] = schema;
        applied.add(key);
      }
    }
  }

  for (final String key in overrides.keys) {
    if (!applied.contains(key)) {
      problems.add('query parameter override was not used: $key');
    }
  }
  if (problems.isNotEmpty) {
    stderr.writeln('contract is not generator-ready:');
    for (final String problem in problems) {
      stderr.writeln('  - $problem');
    }
    stderr.writeln(
      'Fix the backend contract and sync it, or add one reviewed string override in tool/gen_api.dart.',
    );
    exit(1);
  }
  return operationCount;
}

String _overrideKey(String method, String path, String name) =>
    '${method.toUpperCase()} $path:$name';

Map<String, Object?> _readObject(File file) {
  final Object? decoded = jsonDecode(file.readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    stderr.writeln('${file.path} is not a JSON object');
    exit(66);
  }
  return decoded;
}

Map<String, Object?> _expectMap(Object? value, String where) {
  if (value is Map<String, Object?>) {
    return value;
  }
  stderr.writeln('$where is not an object');
  exit(66);
}

Map<String, File> _existingDartFiles(Directory directory) {
  if (!directory.existsSync()) {
    return <String, File>{};
  }
  final String prefix = '${directory.path.replaceAll('\\', '/')}/';
  return <String, File>{
    for (final File file in directory.listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart'))
        file.path.replaceAll('\\', '/').substring(prefix.length): file,
  };
}

void _removeEmptyDirectories(Directory directory) {
  if (!directory.existsSync()) {
    return;
  }
  final List<Directory> children = directory.listSync().whereType<Directory>().toList(
    growable: false,
  );
  for (final Directory child in children) {
    _removeEmptyDirectories(child);
    if (child.listSync().isEmpty) {
      child.deleteSync();
    }
  }
}

const Set<String> _httpMethods = {'get', 'post', 'put', 'patch', 'delete', 'head', 'options'};
