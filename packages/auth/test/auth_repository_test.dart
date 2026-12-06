import 'dart:async';
import 'dart:convert';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';
import 'support/recording_adapter.dart';

void main() {
  late FixedClock clock;
  late MemoryLogger logger;
  late RecordingAdapter adapter;

  AuthRepository repositoryWith(
    FutureOr<ResponseBody> Function(RequestOptions) responder, {
    String? token = 'access-1',
  }) {
    adapter = RecordingAdapter(responder);
    logger = MemoryLogger();
    final http = BkdashHttp(
      baseUrl: Uri.parse('https://api.example'),
      logger: logger,
      accessToken: token == null ? null : () async => token,
      adapter: adapter,
    );
    addTearDown(http.dispose);
    return AuthRepository(http.api, clock);
  }

  Map<String, Object?> bodyOf(RequestOptions request) =>
      jsonDecode(request.data! as String) as Map<String, Object?>;

  setUp(() {
    clock = FixedClock(DateTime.utc(2026, 12, 6, 9));
  });

  group('register', () {
    test('sends the contract body without a session header or a key', () async {
      final repository = repositoryWith(
        (_) => jsonResponse(<String, Object?>{'userId': 'user-9'}, statusCode: 201),
      );

      final userId = await repository.register(
        email: 'new@example.com',
        phone: '+9647701112223',
        fullName: 'New Customer',
        locale: 'ar',
      );

      expect(userId, 'user-9');
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/v1/auth/register');
      expect(request.headers['Authorization'], isNull);
      expect(request.headers[Idempotency.header], isNull);
      expect(bodyOf(request), <String, Object?>{
        'email': 'new@example.com',
        'phone': '+9647701112223',
        'fullName': 'New Customer',
        'locale': 'ar',
      });
    });

    test('omits the locale when the caller has none', () async {
      final repository = repositoryWith(
        (_) => jsonResponse(<String, Object?>{'userId': 'user-9'}, statusCode: 201),
      );

      await repository.register(
        email: 'new@example.com',
        phone: '+9647701112223',
        fullName: 'New Customer',
      );

      expect(bodyOf(adapter.requests.single).containsKey('locale'), isFalse);
    });
  });

  group('OTP', () {
    test('requestOtp sends the neutral request and ignores the answer', () async {
      final repository = repositoryWith(
        (_) => jsonResponse(<String, Object?>{'ok': true}, statusCode: 202),
      );

      await repository.requestOtp('staff@example.com');

      final request = adapter.requests.single;
      expect(request.path, '/v1/auth/otp/request');
      expect(request.headers['Authorization'], isNull);
      expect(request.headers[Idempotency.header], isNull);
      expect(bodyOf(request), <String, Object?>{'email': 'staff@example.com'});
    });

    test('verifyOtp maps the pair from the injected clock', () async {
      final repository = repositoryWith(
        (_) => jsonResponse(pairJson(accessToken: 'access-9', refreshToken: 'refresh-9')),
      );

      final pair = await repository.verifyOtp(email: 'staff@example.com', code: '654321');

      expect(pair.accessToken, 'access-9');
      expect(pair.refreshToken, 'refresh-9');
      expect(pair.accessExpiresAt, clock.now().add(const Duration(minutes: 15)));
      expect(bodyOf(adapter.requests.single), <String, Object?>{
        'email': 'staff@example.com',
        'code': '654321',
      });
    });
  });

  test('refresh sends only the refresh token, without the session header', () async {
    final repository = repositoryWith(
      (_) => jsonResponse(pairJson(accessToken: 'access-2', refreshToken: 'refresh-2')),
    );

    final pair = await repository.refresh('refresh-1');

    expect(pair.refreshToken, 'refresh-2');
    final request = adapter.requests.single;
    expect(request.path, '/v1/auth/refresh');
    expect(request.headers['Authorization'], isNull);
    expect(request.headers[Idempotency.header], isNull);
    expect(bodyOf(request), <String, Object?>{'refreshToken': 'refresh-1'});
  });

  test('logout sends the refresh token and accepts the constant answer', () async {
    final repository = repositoryWith((_) => jsonResponse(<String, Object?>{'ok': true}));

    await repository.logout('refresh-1');

    final request = adapter.requests.single;
    expect(request.path, '/v1/auth/logout');
    expect(bodyOf(request), <String, Object?>{'refreshToken': 'refresh-1'});
  });

  group('me', () {
    test('maps the claims and uses the session token', () async {
      final repository = repositoryWith(
        (_) => jsonResponse(<String, Object?>{
          'sub': 'user-1',
          'role': 'STAFF',
          'permissions': <String>['sales:read', 'future:new'],
          'sid': 'sid-1',
        }),
      );

      final claims = await repository.me();

      expect(claims.userId, 'user-1');
      expect(claims.role, Role.staff);
      expect(claims.permissions, <Permission>{Permission.salesRead});
      expect(claims.sid, 'sid-1');
      expect(adapter.requests.single.headers['Authorization'], 'Bearer access-1');
    });

    test('a CUSTOMER token cannot list itself a permission', () async {
      final repository = repositoryWith(
        (_) => jsonResponse(<String, Object?>{
          'sub': 'user-1',
          'role': 'CUSTOMER',
          'permissions': <String>['sales:read'],
          'sid': 'sid-1',
        }),
      );

      final claims = await repository.me();

      expect(
        Permissions(role: claims.role, granted: claims.permissions).can(Permission.salesRead),
        isFalse,
      );
    });
  });

  group('failures', () {
    test('401 is an UnauthorizedFailure with the support code', () async {
      final repository = repositoryWith(
        (_) => jsonResponse(errorEnvelope('unauthorized', correlationId: 'c-401'), statusCode: 401),
      );

      await expectLater(
        repository.me(),
        throwsA(
          isA<UnauthorizedFailure>().having((f) => f.correlationId, 'correlationId', 'c-401'),
        ),
      );
    });

    test('422 is a BusinessFailure with the backend code', () async {
      final repository = repositoryWith(
        (_) => jsonResponse(
          errorEnvelope('insufficient_stock', correlationId: 'c-422'),
          statusCode: 422,
        ),
      );

      await expectLater(
        repository.verifyOtp(email: 'staff@example.com', code: '111111'),
        throwsA(
          isA<BusinessFailure>()
              .having((f) => f.businessCode, 'businessCode', 'insufficient_stock')
              .having((f) => f.correlationId, 'correlationId', 'c-422'),
        ),
      );
    });

    test('429 keeps the Retry-After of the answer', () async {
      final repository = repositoryWith(
        (_) => jsonResponse(
          errorEnvelope('rate_limited'),
          statusCode: 429,
          headers: <String, List<String>>{
            'retry-after': <String>['7'],
          },
        ),
      );

      await expectLater(
        repository.requestOtp('staff@example.com'),
        throwsA(
          isA<RateLimitedFailure>().having(
            (f) => f.retryAfter,
            'retryAfter',
            const Duration(seconds: 7),
          ),
        ),
      );
    });

    test('a 500 with an HTML body is still a ServerFailure', () async {
      final repository = repositoryWith(
        (_) => ResponseBody.fromString(
          '<html>gateway</html>',
          500,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.textPlainContentType],
          },
        ),
      );

      await expectLater(repository.me(), throwsA(isA<ServerFailure>()));
    });
  });

  test('no token or OTP code reaches the log', () async {
    final repository = repositoryWith(
      (_) => jsonResponse(pairJson(accessToken: 'access-secret', refreshToken: 'refresh-secret')),
    );

    await repository.verifyOtp(email: 'staff@example.com', code: '654321');

    final logged = logger.messages.join(' ');
    expect(logged, isNot(contains('access-secret')));
    expect(logged, isNot(contains('refresh-secret')));
    expect(logged, isNot(contains('654321')));
  });
}
