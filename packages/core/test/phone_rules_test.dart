import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

void main() {
  group('PhoneRules.toE164', () {
    test('reads a national number in the selected country, with or without the trunk zero', () {
      expect(
        PhoneRules.toE164(isoCode: 'SY', callingCode: '963', input: '933 111 222'),
        '+963933111222',
      );
      expect(
        PhoneRules.toE164(isoCode: 'SY', callingCode: '963', input: '0933111222'),
        '+963933111222',
      );
      expect(
        PhoneRules.toE164(isoCode: 'US', callingCode: '1', input: '(201) 555-0123'),
        '+12015550123',
      );
    });

    test('accepts the + and 00 international forms of the selected country', () {
      expect(
        PhoneRules.toE164(isoCode: 'SY', callingCode: '+963', input: '+963 933 111 222'),
        '+963933111222',
      );
      expect(
        PhoneRules.toE164(isoCode: 'SY', callingCode: '963', input: '00963 933 111 222'),
        '+963933111222',
      );
      expect(
        PhoneRules.toE164(isoCode: 'US', callingCode: '1', input: '001 (201) 555-0123'),
        '+12015550123',
      );
    });

    test('rejects empty, invalid and foreign numbers', () {
      expect(PhoneRules.toE164(isoCode: 'SY', callingCode: '963', input: ''), isNull);
      expect(PhoneRules.toE164(isoCode: 'SY', callingCode: '963', input: '   '), isNull);
      expect(PhoneRules.toE164(isoCode: 'SY', callingCode: '963', input: '0912345678'), isNull);
      expect(PhoneRules.toE164(isoCode: 'US', callingCode: '1', input: '5550109999'), isNull);
      expect(
        PhoneRules.toE164(isoCode: 'SY', callingCode: '963', input: '+1 (201) 555-0123'),
        isNull,
        reason: 'a number from another country is refused',
      );
      expect(
        PhoneRules.toE164(isoCode: 'US', callingCode: '1', input: '0933111222'),
        isNull,
        reason: 'a national number must be valid for the selected country',
      );
    });

    test('rejects an unknown country and a calling code that disagrees with it', () {
      expect(PhoneRules.toE164(isoCode: 'ZZ', callingCode: '963', input: '0933111222'), isNull);
      expect(PhoneRules.toE164(isoCode: 'SY', callingCode: '1', input: '0933111222'), isNull);
    });
  });

  group('PhoneRules.problem', () {
    test('distinguishes required, invalid and valid values', () {
      expect(PhoneRules.problem(isoCode: 'SY', callingCode: '963', raw: ''), PhoneProblem.required);
      expect(
        PhoneRules.problem(isoCode: 'SY', callingCode: '963', raw: '0912345678'),
        PhoneProblem.invalid,
      );
      expect(PhoneRules.problem(isoCode: 'SY', callingCode: '963', raw: '0933111222'), isNull);
    });

    test('an optional number accepts an empty value', () {
      expect(
        PhoneRules.problem(isoCode: 'SY', callingCode: '963', raw: '  ', required: false),
        isNull,
      );
      expect(
        PhoneRules.problem(isoCode: 'SY', callingCode: '963', raw: '12', required: false),
        PhoneProblem.invalid,
      );
    });
  });

  group('PhoneRules.parseStored', () {
    test('an empty value keeps the default country and an empty national number', () {
      expect(PhoneRules.parseStored(null).isoCode, PhoneRules.defaultIsoCode);
      final PhoneNumberParts empty = PhoneRules.parseStored('  ');
      expect(empty.isoCode, 'SY');
      expect(empty.callingCode, '963');
      expect(empty.nationalNumber, isEmpty);
    });

    test('splits a full international number into its country and national parts', () {
      final PhoneNumberParts us = PhoneRules.parseStored('+1 (201) 555-0123');
      expect(us.isoCode, 'US');
      expect(us.callingCode, '1');
      expect(us.nationalNumber, '2015550123');

      final PhoneNumberParts sy = PhoneRules.parseStored('+963 933 111 222');
      expect(sy.isoCode, 'SY');
      expect(sy.callingCode, '963');
      expect(sy.nationalNumber, '933111222');
    });

    test('reads the 00 international prefix and the default country for local numbers', () {
      final PhoneNumberParts prefixed = PhoneRules.parseStored('0012015550123');
      expect(prefixed.isoCode, 'US');
      expect(prefixed.callingCode, '1');
      expect(prefixed.nationalNumber, '2015550123');

      final PhoneNumberParts local = PhoneRules.parseStored('0933111222');
      expect(local.isoCode, 'SY');
      expect(local.callingCode, '963');
      expect(local.nationalNumber, '933111222');
    });

    test('a legacy local number that fails the plan opens without its trunk zero', () {
      final PhoneNumberParts legacy = PhoneRules.parseStored('0912345678');
      expect(legacy.isoCode, 'SY');
      expect(legacy.callingCode, '963');
      expect(legacy.nationalNumber, '912345678');
    });

    test('an unparsable value falls back to the default country with its digits only', () {
      final PhoneNumberParts fallback = PhoneRules.parseStored('not a phone');
      expect(fallback.isoCode, 'SY');
      expect(fallback.callingCode, '963');
      expect(fallback.nationalNumber, isEmpty);

      final PhoneNumberParts mixed = PhoneRules.parseStored('09xx');
      expect(mixed.isoCode, 'SY');
      expect(mixed.callingCode, '963');
      expect(mixed.nationalNumber, '9');
    });
  });
}
