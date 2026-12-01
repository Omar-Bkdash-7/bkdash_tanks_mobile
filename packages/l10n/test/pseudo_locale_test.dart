import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accents every vowel, so a hard-coded string is obvious', () {
    expect(pseudoLocalize('Retry'), contains('Rëtry'));
  });

  test('keeps digits and braces, so a failure still names its key', () {
    final pseudo = pseudoLocalize('Support code: {code} 404');

    expect(pseudo, contains('{code}'));
    expect(pseudo, contains('404'));
    expect(pseudo, contains('Süppört'));
  });

  test('grows by about a third, so an overflow shows up under a test', () {
    const source = 'Button label that must fit';

    expect(pseudoLocalize(source).length, greaterThan(source.length));
    expect(pseudoLocalize(source).length, lessThan(source.length * 2));
  });

  test('wraps the text in brackets and leaves an empty string alone', () {
    expect(pseudoLocalize('x').startsWith('⟦'), isTrue);
    expect(pseudoLocalize('x').endsWith('⟧'), isTrue);
    expect(pseudoLocalize(''), '');
  });
}
