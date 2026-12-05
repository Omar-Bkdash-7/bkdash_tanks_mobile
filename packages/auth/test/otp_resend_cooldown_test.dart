import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 9);
  late FixedClock clock;
  late MemorySecureStorage storage;
  late OtpResendCooldown cooldown;

  setUp(() {
    clock = FixedClock(now);
    storage = MemorySecureStorage();
    cooldown = OtpResendCooldown(
      storage: storage,
      clock: clock,
      interval: const Duration(seconds: 60),
    );
  });

  test('an identity that never asked may resend', () async {
    expect(await cooldown.mayResend('new.customer@example.com'), isTrue);
    expect(await cooldown.remaining('new.customer@example.com'), Duration.zero);
  });

  test('after a request the identity waits the configured interval', () async {
    await cooldown.start('new.customer@example.com');

    expect(await cooldown.remaining('new.customer@example.com'), const Duration(seconds: 60));
    expect(await cooldown.mayResend('new.customer@example.com'), isFalse);

    clock.advance(const Duration(seconds: 60));
    expect(await cooldown.mayResend('new.customer@example.com'), isTrue);
  });

  test('the countdown is the deployment\'s, read from /v1/config', () async {
    // A deployment of 30 seconds must show a 30-second countdown: the client
    // counts the published value, not a constant 60 of its own (which told the
    // user "resend now" while auth answered 429).
    final config = SystemConfig.fromJson({
      'apiVersion': 'v1',
      'contractVersion': '2026-11-30.1',
      'baseCurrency': 'USD',
      'secondaryCurrency': 'SYP',
      'currencies': ['USD', 'SYP'],
      'factoryTimezone': 'Asia/Damascus',
      'money': {'amountDecimals': 2, 'priceDecimals': 6, 'quantityDecimals': 3},
      'pagination': {'defaultLimit': 50, 'maxLimit': 200},
      'auth': {'accessTokenTtlSeconds': 900, 'otpResendIntervalSeconds': 30},
      'orderStates': {
        'draft': {
          'customer': ['confirm', 'cancel'],
          'staff': ['confirm'],
        },
      },
    });
    final published = OtpResendCooldown.of(config, storage: storage, clock: clock);

    await published.start('first@example.com');

    expect(await published.remaining('first@example.com'), const Duration(seconds: 30));
  });

  test('the countdown is rounded by the clock, not by a timer', () async {
    await cooldown.start('new.customer@example.com');
    clock.advance(const Duration(seconds: 45));

    expect(await cooldown.remaining('new.customer@example.com'), const Duration(seconds: 15));
  });

  test('a restart reads the same cooldown: the record is persisted', () async {
    await cooldown.start('new.customer@example.com');
    clock.advance(const Duration(seconds: 20));

    final restarted = OtpResendCooldown(
      storage: storage,
      clock: clock,
      interval: const Duration(seconds: 60),
    );

    expect(await restarted.remaining('new.customer@example.com'), const Duration(seconds: 40));
  });

  test('another identity is never blocked by this one', () async {
    await cooldown.start('first@example.com');

    expect(await cooldown.mayResend('second@example.com'), isTrue);
  });

  test('one record holds every identity, never one key per address', () async {
    await cooldown.start('first@example.com');
    await cooldown.start('second@example.com');

    expect(storage.writes, ['bkdash.otp.resend', 'bkdash.otp.resend']);
  });

  test('clear drops every cooldown, for the logout wipe', () async {
    await cooldown.start('first@example.com');

    await cooldown.clear();

    expect(storage.values, isEmpty);
    expect(await cooldown.mayResend('first@example.com'), isTrue);
  });

  test('a record this build cannot read is treated as absent', () async {
    storage.values['bkdash.otp.resend'] = 'not json';

    expect(await cooldown.mayResend('first@example.com'), isTrue);
  });
}
