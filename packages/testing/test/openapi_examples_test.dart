import 'dart:convert';

import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every OpenAPI payload example decodes into its generated DTO', () {
    expect(openApiExampleFixtures, hasLength(34));

    for (final OpenApiExampleFixture fixture in openApiExampleFixtures) {
      final Object decoded = fixture.decode(fixture.payload);

      expect(decoded.runtimeType.toString(), fixture.dtoName, reason: fixture.source);
      expect(() => jsonEncode(decoded), returnsNormally, reason: fixture.source);
    }
  });

  test('every money-like example value remains a string', () {
    for (final OpenApiExampleFixture fixture in openApiExampleFixtures) {
      _checkMoney(fixture.payload, fixture.source, r'$');
    }
  });
}

final RegExp _moneyField = RegExp(
  r'(amount|price|cost|balance|quantity|qty|rate)$',
  caseSensitive: false,
);

void _checkMoney(Object? value, String fixture, String path) {
  if (value is Map<String, Object?>) {
    for (final MapEntry<String, Object?> entry in value.entries) {
      final String childPath = '$path.${entry.key}';
      if (entry.value is num && _moneyField.hasMatch(entry.key)) {
        fail('$fixture: $childPath is ${entry.value.runtimeType}, not a string');
      }
      _checkMoney(entry.value, fixture, childPath);
    }
  } else if (value is List<Object?>) {
    for (var index = 0; index < value.length; index++) {
      _checkMoney(value[index], fixture, '$path[$index]');
    }
  }
}
