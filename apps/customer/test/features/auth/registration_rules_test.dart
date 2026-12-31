import 'package:bkdash_customer/features/auth/domain/registration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('emailProblem mirrors z.email().max(254)', () {
    test('accepts the addresses the contract accepts', () {
      for (final String email in <String>[
        'a@b.co',
        'first.last+tag@example.com',
        "o'hara@example.ie",
        'x_y-z@sub.domain.org',
        "user's+alias@example.travel",
      ]) {
        expect(RegistrationRules.emailProblem(email), isNull, reason: email);
      }
    });

    test('refuses a missing, malformed or dot-less address', () {
      expect(RegistrationRules.emailProblem(null), EmailProblem.required);
      expect(RegistrationRules.emailProblem('   '), EmailProblem.required);
      expect(RegistrationRules.emailProblem('plain'), EmailProblem.invalid);
      expect(RegistrationRules.emailProblem('a@b'), EmailProblem.invalid);
      expect(RegistrationRules.emailProblem('a b@c.com'), EmailProblem.invalid);
      expect(RegistrationRules.emailProblem('.a@b.co'), EmailProblem.invalid);
      expect(RegistrationRules.emailProblem('a..b@c.com'), EmailProblem.invalid);
      expect(RegistrationRules.emailProblem('a@b.c'), EmailProblem.invalid);
      expect(RegistrationRules.emailProblem('a@b.co.'), EmailProblem.invalid);
    });

    test('draws the line at 254 characters after trimming', () {
      final String atLimit = '${'a' * 242}@example.com';
      final String over = '${'a' * 243}@example.com';
      expect(atLimit.length, RegistrationRules.maxEmailLength);
      expect(RegistrationRules.emailProblem(atLimit), isNull);
      expect(RegistrationRules.emailProblem(' $atLimit '), isNull);
      expect(RegistrationRules.emailProblem(over), EmailProblem.tooLong);
    });
  });

  group('nameProblem mirrors trim().min(1).max(120)', () {
    test('accepts a name of 1 to 120 characters after trimming', () {
      expect(RegistrationRules.nameProblem('Ali'), isNull);
      expect(RegistrationRules.nameProblem('  Ali  '), isNull);
      expect(RegistrationRules.nameProblem('a' * 120), isNull);
      expect(RegistrationRules.nameProblem('  ${'a' * 120}  '), isNull);
    });

    test('refuses an empty or over-long name', () {
      expect(RegistrationRules.nameProblem(null), NameProblem.required);
      expect(RegistrationRules.nameProblem('   '), NameProblem.required);
      expect(RegistrationRules.nameProblem('a' * 121), NameProblem.tooLong);
    });
  });

  group('toE164', () {
    test('composes a national number with the selected calling code', () {
      expect(RegistrationRules.toE164(callingCode: '963', input: '0999 123 456'), '+963999123456');
      expect(RegistrationRules.toE164(callingCode: '963', input: '999123456'), '+963999123456');
      expect(RegistrationRules.toE164(callingCode: '+963', input: '999123456'), '+963999123456');
    });

    test('keeps a full international number of the selected country, with + or 00', () {
      expect(
        RegistrationRules.toE164(callingCode: '963', input: '+963 999 123 456'),
        '+963999123456',
      );
      expect(
        RegistrationRules.toE164(callingCode: '963', input: '00963 999 123 456'),
        '+963999123456',
      );
      expect(
        RegistrationRules.toE164(callingCode: '1', isoCode: 'US', input: '+1 (201) 555-0123'),
        '+12015550123',
      );
      expect(
        RegistrationRules.toE164(callingCode: '963', input: '+1 (201) 555-0123'),
        isNull,
        reason: 'a number from another country is refused',
      );
    });

    test('validates the national number against the selected country', () {
      expect(RegistrationRules.toE164(callingCode: '963', input: '0912345678'), isNull);
      expect(
        RegistrationRules.toE164(callingCode: '1', isoCode: 'US', input: '555 010 9999'),
        isNull,
      );
    });

    test('refuses letters, an empty value and a number past 15 digits', () {
      expect(RegistrationRules.toE164(callingCode: '963', input: ''), isNull);
      expect(RegistrationRules.toE164(callingCode: '963', input: 'abc'), isNull);
      expect(RegistrationRules.toE164(callingCode: '963', input: '+0123456789'), isNull);
      expect(RegistrationRules.toE164(callingCode: '963', input: '+1234567890123456'), isNull);
    });

    test('phoneProblem names required and invalid separately', () {
      expect(RegistrationRules.phoneProblem(callingCode: '963', raw: null), PhoneProblem.required);
      expect(RegistrationRules.phoneProblem(callingCode: '963', raw: 'abc'), PhoneProblem.invalid);
      expect(RegistrationRules.phoneProblem(callingCode: '963', raw: '0999 123 456'), isNull);
    });
  });

  test('field paths are the contract names the gateway refuses', () {
    expect(RegistrationField.fromPath('email'), RegistrationField.email);
    expect(RegistrationField.fromPath('fullName'), RegistrationField.fullName);
    expect(RegistrationField.fromPath('phone'), RegistrationField.phone);
    expect(RegistrationField.fromPath('locale'), isNull);
    expect(RegistrationField.fromPath('unknown'), isNull);
  });
}
