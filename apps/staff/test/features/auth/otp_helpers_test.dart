import 'package:bkdash_staff/features/auth/domain/otp_cooldown.dart';
import 'package:bkdash_staff/features/auth/presentation/otp_code_input.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The OTP helpers carry rules a screen should not have to remember: any
/// keyboard's digits reach the contract, and the resend wait survives the app.
void main() {
  group('OtpCodeInputFormatter', () {
    String format(String text) {
      return OtpCodeInputFormatter()
          .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text))
          .text;
    }

    test('keeps ASCII digits and drops spaces, dashes and letters', () {
      expect(format('123 456'), '123456');
      expect(format('12-34-56'), '123456');
      expect(format('abc123xyz'), '123');
    });

    test('maps Eastern Arabic and Persian digits to ASCII', () {
      expect(format('١٢٣٤٥٦'), '123456');
      expect(format('۱۲۳۴۵۶'), '123456');
      expect(format('١2۳4۵6'), '123456');
    });

    test('leaves an empty field empty and puts the caret at the end', () {
      final value = OtpCodeInputFormatter().formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue.empty,
      );

      expect(value.text, isEmpty);
      expect(value.selection, const TextSelection.collapsed(offset: 0));

      final filled = OtpCodeInputFormatter().formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '١٢٣'),
      );
      expect(filled.selection, const TextSelection.collapsed(offset: 3));
    });
  });

  group('OtpCooldown', () {
    final DateTime now = DateTime.utc(2026, 1, 1, 12);
    final OtpCooldown cooldown = OtpCooldown(
      email: ' Staff@Bkdash.example ',
      notBefore: now.add(const Duration(seconds: 30)),
    );

    test('the address match is trimmed and case-insensitive', () {
      expect(cooldown.isFor('staff@bkdash.example'), isTrue);
      expect(cooldown.isFor('other@bkdash.example'), isFalse);
    });

    test('the wait is active until its instant and then reports zero', () {
      expect(cooldown.isActiveAt(now), isTrue);
      expect(cooldown.remainingAt(now), const Duration(seconds: 30));
      expect(cooldown.isActiveAt(now.add(const Duration(seconds: 30))), isFalse);
      expect(cooldown.remainingAt(now.add(const Duration(minutes: 1))), Duration.zero);
    });

    test('the record round-trips and malformed records are refused', () {
      final OtpCooldown? read = OtpCooldown.fromJson(cooldown.toJson());

      expect(read!.email, cooldown.email);
      expect(read.notBefore, cooldown.notBefore);
      expect(OtpCooldown.fromJson(null), isNull);
      expect(OtpCooldown.fromJson(<String, Object?>{'notBefore': 1}), isNull);
      expect(OtpCooldown.fromJson(<String, Object?>{'email': ' ', 'notBefore': 1}), isNull);
      expect(OtpCooldown.fromJson(<String, Object?>{'email': 'a@b.c'}), isNull);
    });
  });
}
