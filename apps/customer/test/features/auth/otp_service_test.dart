import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/features/auth/application/otp_service.dart';
import 'package:bkdash_customer/features/auth/domain/otp_cooldown.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fake_me_backend.dart';
import '../../support/memory_otp_cooldown_store.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 1, 1, 12);

  ({OtpService service, MemoryOtpCooldownStore store}) serviceWith(
    DioResponder responder, {
    MemoryOtpCooldownStore? store,
  }) {
    final module = authModuleFor(responder: responder);
    addTearDown(module.dispose);
    final MemoryOtpCooldownStore cooldowns = store ?? MemoryOtpCooldownStore();
    return (
      service: OtpService(
        module.repository,
        cooldowns,
        FixedClock(now),
        const Duration(seconds: 60),
      ),
      store: cooldowns,
    );
  }

  test('a request sends the trimmed email and persists the config interval', () async {
    RequestOptions? captured;
    final (:service, :store) = serviceWith((request) {
      captured = request;
      return jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
    });

    final OtpRequestResult result = await service.request('  user@example.com ');

    expect(result, isA<OtpCodeSent>());
    expect(captured!.path, '/v1/auth/otp/request');
    expect(jsonDecode(captured!.data! as String), <String, Object?>{'email': 'user@example.com'});
    expect(store.stored, isNotNull);
    expect(store.stored!.email, 'user@example.com');
    expect(store.stored!.notBefore, now.add(const Duration(seconds: 60)));
  });

  test('a 429 request persists Retry-After instead of the config interval', () async {
    final (:service, :store) = serviceWith((request) {
      return jsonResponse(
        <String, Object?>{'code': 'rate_limited', 'message': 'Too many requests'},
        statusCode: 429,
        headers: <String, List<String>>{
          'retry-after': <String>['30'],
        },
      );
    });

    final OtpRequestResult result = await service.request('user@example.com');

    expect(result, isA<OtpRequestLimited>());
    final limited = result as OtpRequestLimited;
    expect(limited.failure.retryAfter, const Duration(seconds: 30));
    expect(store.stored!.notBefore, now.add(const Duration(seconds: 30)));
  });

  test('an active cooldown is returned only for its own address and window', () async {
    final store = MemoryOtpCooldownStore(
      OtpCooldown(email: 'user@example.com', notBefore: now.add(const Duration(seconds: 20))),
    );
    final (:service, store: _) = serviceWith(
      (_) => jsonResponse(<String, Object?>{'ok': true}, statusCode: 202),
      store: store,
    );

    expect(await service.activeCooldown('User@Example.com'), isNotNull);
    expect(await service.activeCooldown('other@example.com'), isNull);

    store.stored = OtpCooldown(
      email: 'user@example.com',
      notBefore: now.subtract(const Duration(seconds: 1)),
    );
    expect(await service.activeCooldown('user@example.com'), isNull);
  });

  test('a valid code returns the token pair for the session to store', () async {
    RequestOptions? captured;
    final String accessToken = testJwt(<String, Object?>{
      'sub': meTestUserId,
      'role': 'CUSTOMER',
      'permissions': <String>[],
      'sid': 'sid-1',
    });
    final (:service, store: _) = serviceWith((request) {
      captured = request;
      return jsonResponse(<String, Object?>{
        'accessToken': accessToken,
        'refreshToken': 'refresh-1',
        'tokenType': 'Bearer',
        'expiresInSeconds': 900,
      });
    });

    final OtpVerifyResult result = await service.verify(
      email: ' user@example.com ',
      code: ' 123456 ',
    );

    expect(result, isA<OtpVerified>());
    expect((result as OtpVerified).tokens.accessToken, accessToken);
    expect(captured!.path, '/v1/auth/otp/verify');
    expect(jsonDecode(captured!.data! as String), <String, Object?>{
      'email': 'user@example.com',
      'code': '123456',
    });
  });

  test('a wrong code carries the attempts the server counted', () async {
    final (:service, store: _) = serviceWith((request) {
      return jsonResponse(<String, Object?>{
        'code': 'invalid_code',
        'message': 'Invalid or expired code',
        'attemptsLeft': 2,
      }, statusCode: 401);
    });

    final OtpVerifyResult result = await service.verify(email: 'user@example.com', code: '000000');

    expect(result, isA<OtpCodeRejected>());
    expect((result as OtpCodeRejected).attemptsLeft, 2);
  });

  test('a lockout keeps its business code and Retry-After', () async {
    final (:service, store: _) = serviceWith((request) {
      return jsonResponse(
        <String, Object?>{'code': 'otp_locked', 'message': 'Too many attempts'},
        statusCode: 429,
        headers: <String, List<String>>{
          'retry-after': <String>['60'],
        },
      );
    });

    final OtpVerifyResult result = await service.verify(email: 'user@example.com', code: '000000');

    expect(result, isA<OtpVerifyLimited>());
    final limited = result as OtpVerifyLimited;
    expect(limited.failure.businessCode, 'otp_locked');
    expect(limited.failure.retryAfter, const Duration(seconds: 60));
  });

  test('an offline verify is a transport failure, not a code refusal', () async {
    final (:service, store: _) = serviceWith((request) {
      throw DioException.connectionError(requestOptions: request, reason: 'offline');
    });

    final OtpVerifyResult result = await service.verify(email: 'user@example.com', code: '123456');

    expect(result, isA<OtpVerifyFailed>());
    expect((result as OtpVerifyFailed).failure, isA<NetworkFailure>());
  });
}
