import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The ARBs are the source of the generated `AppLocalizations`; the generator
/// only warns about a missing translation, so the parity is checked here and
/// fails the build instead.
Map<String, Object?> _arb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

Set<String> _messageKeys(Map<String, Object?> arb) => {
  for (final key in arb.keys)
    if (!key.startsWith('@')) key,
};

void main() {
  final ar = _arb('lib/l10n/app_ar.arb');
  final en = _arb('lib/l10n/app_en.arb');

  test('Arabic is the template and the two files declare their locales', () {
    expect(ar['@@locale'], 'ar');
    expect(en['@@locale'], 'en');
    expect(ar.length, greaterThan(10));
  });

  test('every Arabic key exists in English and vice versa', () {
    final arabic = _messageKeys(ar);
    final english = _messageKeys(en);

    expect(english.difference(arabic), isEmpty, reason: 'English keys with no Arabic source');
    expect(arabic.difference(english), isEmpty, reason: 'Arabic keys with no English text');
  });

  test('no message is empty or still a placeholder', () {
    for (final entry in ar.entries.where((e) => !e.key.startsWith('@'))) {
      expect((entry.value as String).trim(), isNotEmpty, reason: 'ar.${entry.key}');
    }
    for (final entry in en.entries.where((e) => !e.key.startsWith('@'))) {
      expect((entry.value as String).trim(), isNotEmpty, reason: 'en.${entry.key}');
    }
  });

  test('every declared placeholder is used, in both languages', () {
    for (final entry in ar.entries.where((e) => e.key.startsWith('@') && !e.key.startsWith('@@'))) {
      final meta = entry.value as Map<String, Object?>;
      final placeholders =
          (meta['placeholders'] as Map<String, Object?>?)?.keys ?? const <String>{};
      if (placeholders.isEmpty) continue;
      final key = entry.key.substring(1);
      final arText = ar[key]! as String;
      final enText = en[key]! as String;
      for (final placeholder in placeholders) {
        expect(arText, contains(placeholder), reason: 'ar.$key misses $placeholder');
        expect(enText, contains(placeholder), reason: 'en.$key misses $placeholder');
      }
    }
  });
}
