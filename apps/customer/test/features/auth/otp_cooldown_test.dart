import 'package:bkdash_customer/features/auth/domain/otp_cooldown.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 1, 1, 12);

  test('a cooldown belongs to one address, case-insensitively', () {
    final cooldown = OtpCooldown(email: 'User@Example.com', notBefore: now);

    expect(cooldown.isFor('user@example.com'), isTrue);
    expect(cooldown.isFor(' other@example.com'), isFalse);
  });

  test('the wait elapses and clamps at zero', () {
    final cooldown = OtpCooldown(
      email: 'user@example.com',
      notBefore: now.add(const Duration(seconds: 30)),
    );

    expect(cooldown.isActiveAt(now), isTrue);
    expect(cooldown.remainingAt(now), const Duration(seconds: 30));
    expect(cooldown.isActiveAt(now.add(const Duration(seconds: 30))), isFalse);
    expect(cooldown.remainingAt(now.add(const Duration(minutes: 1))), Duration.zero);
  });

  test('the stored record is one JSON object and reads back', () {
    final cooldown = OtpCooldown(email: 'user@example.com', notBefore: now);
    final OtpCooldown? read = OtpCooldown.fromJson(cooldown.toJson());

    expect(read, isNotNull);
    expect(read!.email, 'user@example.com');
    expect(read.notBefore, now);
  });

  test('a malformed record is null instead of a crash', () {
    expect(OtpCooldown.fromJson(null), isNull);
    expect(OtpCooldown.fromJson('nope'), isNull);
    expect(OtpCooldown.fromJson(<String, Object?>{}), isNull);
    expect(OtpCooldown.fromJson(<String, Object?>{'email': 'x@example.com'}), isNull);
    expect(OtpCooldown.fromJson(<String, Object?>{'notBefore': 1}), isNull);
    expect(OtpCooldown.fromJson(<String, Object?>{'email': ' ', 'notBefore': 1}), isNull);
  });
}
