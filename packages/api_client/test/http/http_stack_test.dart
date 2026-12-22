import 'dart:async';
import 'dart:convert';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/http_support.dart';

void main() {
  group('the factory', () {
    test('sets the contract timeouts, JSON and gzip', () {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp();

      expect(http.dio.options.connectTimeout, const Duration(seconds: 10));
      expect(http.dio.options.receiveTimeout, const Duration(seconds: 30));
      expect(http.dio.options.sendTimeout, const Duration(seconds: 30));
      expect(http.dio.options.headers[Headers.acceptHeader], Headers.jsonContentType);
      expect(http.dio.options.headers['accept-encoding'], 'gzip');
      expect(http.dio.options.baseUrl, 'https://api.example');
    });

    test('honours a configurable timeout', () {
      final http = BkdashHttp(
        baseUrl: Uri.parse('https://api.example'),
        logger: MemoryLogger(),
        connectTimeout: const Duration(seconds: 2),
        receiveTimeout: const Duration(seconds: 5),
        adapter: RecordingAdapter((_) => jsonResponse(<String, Object?>{})),
      );

      expect(http.dio.options.connectTimeout, const Duration(seconds: 2));
      expect(http.dio.options.receiveTimeout, const Duration(seconds: 5));
    });

    test('tunes the native HttpClient pool for mobile connections', () async {
      final http = BkdashHttp(baseUrl: Uri.parse('https://api.example'), logger: MemoryLogger());
      addTearDown(http.dispose);

      final adapter = http.dio.httpClientAdapter;
      expect(adapter, isA<IOHttpClientAdapter>());
      final client = (adapter as IOHttpClientAdapter).createHttpClient!();
      addTearDown(() => client.close(force: true));

      expect(client.idleTimeout, const Duration(seconds: 15));
      expect(client.maxConnectionsPerHost, 6);
    });

    test('honours configurable HttpClient pool settings', () async {
      final http = BkdashHttp(
        baseUrl: Uri.parse('https://api.example'),
        logger: MemoryLogger(),
        idleTimeout: const Duration(seconds: 20),
        maxConnectionsPerHost: 4,
      );
      addTearDown(http.dispose);

      final client = (http.dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient!();
      addTearDown(() => client.close(force: true));

      expect(client.idleTimeout, const Duration(seconds: 20));
      expect(client.maxConnectionsPerHost, 4);
    });

    test('refuses invalid HttpClient pool settings', () {
      expect(
        () => BkdashHttp(
          baseUrl: Uri.parse('https://api.example'),
          logger: MemoryLogger(),
          idleTimeout: Duration.zero,
        ),
        throwsArgumentError,
      );
      expect(
        () => BkdashHttp(
          baseUrl: Uri.parse('https://api.example'),
          logger: MemoryLogger(),
          maxConnectionsPerHost: 0,
        ),
        throwsArgumentError,
      );
    });

    test('refuses a base URL that is not an origin', () {
      expect(
        () => BkdashHttp(baseUrl: Uri.parse('/v1'), logger: MemoryLogger()),
        throwsArgumentError,
      );
      expect(
        () => BkdashHttp(baseUrl: Uri.parse('ftp://api.example'), logger: MemoryLogger()),
        throwsArgumentError,
      );
    });

    test('exposes the generated facade and a warning stream', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp();

      expect(http.api.config, isA<ConfigClient>());
      expect(http.api.me, isA<MeClient>());
      expect(http.rateDeviationWarnings, isA<Stream<RateDeviationWarning>>());
      await http.dispose();
    });
  });

  group('correlation id', () {
    test('every request carries a UUID and the response keeps it', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp();

      await http.dio.get<Map<String, Object?>>('/v1/config');

      expect(
        adapter.requests.single.headers[CorrelationIdInterceptor.defaultHeader],
        '00000000-0000-4000-8000-000000000001',
      );
      expect(
        adapter.requests.single.extra[CorrelationIdInterceptor.extraKey],
        '00000000-0000-4000-8000-000000000001',
      );
    });

    test('a caller-supplied id is kept', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp();

      await http.dio.get<Map<String, Object?>>(
        '/v1/config',
        options: Options(headers: <String, Object?>{'X-Correlation-Id': 'caller-chosen'}),
      );

      expect(
        adapter.requests.single.headers[CorrelationIdInterceptor.defaultHeader],
        'caller-chosen',
      );
    });

    test('a retried request reuses the same id', () async {
      var calls = 0;
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
        maxAttempts: 2,
        responder: (RequestOptions request) {
          calls++;
          if (calls == 1) {
            throw DioException.connectionError(requestOptions: request, reason: 'reset');
          }
          return jsonResponse(<String, Object?>{'ok': true});
        },
      );

      await http.dio.get<Map<String, Object?>>('/v1/config');

      expect(adapter.requests, hasLength(2));
      expect(
        adapter.requests.map((RequestOptions r) => r.headers['x-correlation-id']).toSet(),
        <String>{'00000000-0000-4000-8000-000000000001'},
      );
    });
  });

  group('auth header', () {
    test('adds the bearer token', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(token: 'access-1');

      await http.dio.get<Map<String, Object?>>('/v1/me');

      expect(adapter.requests.single.headers['Authorization'], 'Bearer access-1');
    });

    test('keeps a caller header (the refresh call must not use the old token)', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(token: 'expired');

      await http.dio.post<Map<String, Object?>>(
        '/v1/auth/refresh',
        options: Options(
          headers: <String, Object?>{'authorization': 'Bearer refresh-call'},
          extra: <String, Object?>{Idempotency.extraKey: 'refresh-key-1'},
        ),
      );

      expect(adapter.requests.single.headers['authorization'], 'Bearer refresh-call');
    });

    test('sends no header when there is no session', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(token: null);

      await http.dio.get<Map<String, Object?>>('/v1/config');

      expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('a session that cannot produce a token surfaces its own failure', () async {
      final http = BkdashHttp(
        baseUrl: Uri.parse('https://api.example'),
        logger: MemoryLogger(),
        accessToken: () async => throw const UnauthorizedFailure(message: 'signed out'),
        adapter: RecordingAdapter((_) => jsonResponse(<String, Object?>{})),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/me'),
        throwsA(
          isA<UnauthorizedFailure>().having(
            (UnauthorizedFailure f) => f.message,
            'message',
            'signed out',
          ),
        ),
      );
    });
  });

  group('idempotency', () {
    test('a POST without a key is a caller bug, not a request', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp();

      await expectLater(
        http.dio.post<Map<String, Object?>>('/v1/orders', data: <String, Object?>{}),
        throwsA(isA<ArgumentError>()),
      );
      expect(adapter.requests, isEmpty);
    });

    test('a header-only key is refused: the interceptor reads Options.extra', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp();

      await expectLater(
        http.dio.post<Map<String, Object?>>(
          '/v1/orders',
          data: <String, Object?>{},
          options: Options(headers: <String, Object?>{Idempotency.header: 'order-123-key'}),
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(adapter.requests, isEmpty);
    });

    test('a key shorter than eight characters is refused', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp();

      await expectLater(
        http.dio.post<Map<String, Object?>>(
          '/v1/orders',
          options: Options(extra: <String, Object?>{Idempotency.extraKey: 'short'}),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('a valid key becomes the contract header', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp();

      await http.dio.post<Map<String, Object?>>(
        '/v1/orders',
        options: Options(extra: <String, Object?>{Idempotency.extraKey: 'order-123-key'}),
      );

      expect(adapter.requests.single.headers[Idempotency.header], 'order-123-key');
    });

    test('a POST retries a network failure with the same key', () async {
      final keys = <Object?>[];
      var calls = 0;
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
        maxAttempts: 2,
        responder: (RequestOptions request) {
          calls++;
          keys.add(request.headers[Idempotency.header]);
          if (calls == 1) {
            throw DioException.connectionError(requestOptions: request, reason: 'offline');
          }
          return jsonResponse(<String, Object?>{'id': 'o-1'}, statusCode: 201);
        },
      );

      await http.dio.post<Map<String, Object?>>(
        '/v1/orders',
        options: Options(extra: <String, Object?>{Idempotency.extraKey: 'order-123-key'}),
      );

      expect(adapter.requests, hasLength(2));
      expect(keys, <Object?>['order-123-key', 'order-123-key']);
    });

    test('a POST is not retried on a 5xx', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
        maxAttempts: 3,
        responder: (RequestOptions request) =>
            jsonResponse(envelope('internal_error'), statusCode: 500),
      );

      await expectLater(
        http.dio.post<Map<String, Object?>>(
          '/v1/orders',
          options: Options(extra: <String, Object?>{Idempotency.extraKey: 'order-123-key'}),
        ),
        throwsA(isA<ServerFailure>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('a GET needs no key', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp();

      await http.dio.get<Map<String, Object?>>('/v1/config');

      expect(adapter.requests.single.headers.containsKey(Idempotency.header), isFalse);
    });
  });

  group('retry', () {
    test('a GET backs off with jitter and then succeeds', () async {
      var calls = 0;
      final (:http, :adapter, logger: _, :sleeps) = buildHttp(
        maxAttempts: 3,
        responder: (RequestOptions request) {
          calls++;
          if (calls < 3) {
            throw DioException.connectionError(requestOptions: request, reason: 'reset');
          }
          return jsonResponse(<String, Object?>{'ok': true});
        },
      );

      await http.dio.get<Map<String, Object?>>('/v1/config');

      expect(adapter.requests, hasLength(3));
      expect(sleeps, hasLength(2));
      // Equal jitter: each wait is between half and all of the 300 ms step.
      expect(sleeps[0].inMilliseconds, inInclusiveRange(150, 300));
      expect(sleeps[1].inMilliseconds, inInclusiveRange(300, 600));
    });

    test('gives up after maxAttempts', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
        maxAttempts: 2,
        responder: (RequestOptions request) =>
            throw DioException.connectionError(requestOptions: request, reason: 'offline'),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/config'),
        throwsA(isA<NetworkFailure>()),
      );
      expect(adapter.requests, hasLength(2));
    });

    test('a request can opt out of retrying', () async {
      final (:http, :adapter, logger: _, :sleeps) = buildHttp(
        maxAttempts: 3,
        responder: (RequestOptions request) =>
            throw DioException.connectionError(requestOptions: request, reason: 'offline'),
      );
      addTearDown(http.dispose);

      await expectLater(
        http.dio.get<Map<String, Object?>>(
          '/v1/config',
          options: Options(extra: <String, Object?>{RetryInterceptor.skipKey: true}),
        ),
        throwsA(isA<NetworkFailure>()),
      );
      expect(adapter.requests, hasLength(1));
      expect(sleeps, isEmpty);
    });

    test('honours Retry-After instead of its own backoff', () async {
      var calls = 0;
      final (:http, adapter: _, logger: _, :sleeps) = buildHttp(
        maxAttempts: 2,
        responder: (RequestOptions request) {
          calls++;
          if (calls == 1) {
            return jsonResponse(
              envelope('rate_limited'),
              statusCode: 429,
              headers: <String, List<String>>{
                'retry-after': <String>['2'],
              },
            );
          }
          return jsonResponse(<String, Object?>{'ok': true});
        },
      );

      await http.dio.get<Map<String, Object?>>('/v1/config');

      expect(sleeps, <Duration>[const Duration(seconds: 2)]);
    });

    test('a 409 in progress is not retried', () async {
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
        maxAttempts: 3,
        responder: (RequestOptions request) =>
            jsonResponse(envelope('request_in_progress'), statusCode: 409),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/invoices/i-1'),
        throwsA(isA<ConflictFailure>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('POST keeps its key and correlation id across the retry', () async {
      var calls = 0;
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
        maxAttempts: 2,
        responder: (RequestOptions request) {
          calls++;
          if (calls == 1) {
            throw DioException.receiveTimeout(
              timeout: const Duration(seconds: 30),
              requestOptions: request,
            );
          }
          return jsonResponse(<String, Object?>{'ok': true}, statusCode: 201);
        },
      );

      await http.dio.post<Map<String, Object?>>(
        '/v1/orders',
        options: Options(extra: <String, Object?>{Idempotency.extraKey: 'order-123-key'}),
      );

      expect(adapter.requests, hasLength(2));
      expect(adapter.requests.last.headers[Idempotency.header], 'order-123-key');
      expect(
        adapter.requests.last.headers[CorrelationIdInterceptor.defaultHeader],
        adapter.requests.first.headers[CorrelationIdInterceptor.defaultHeader],
      );
    });
  });

  group('error mapping', () {
    test('a connect timeout is a TimeoutFailure', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (RequestOptions request) => throw DioException.connectionTimeout(
          timeout: const Duration(seconds: 10),
          requestOptions: request,
        ),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/config'),
        throwsA(isA<TimeoutFailure>()),
      );
    });

    test('a receive timeout is a TimeoutFailure', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (RequestOptions request) => throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 30),
          requestOptions: request,
        ),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/config'),
        throwsA(isA<TimeoutFailure>()),
      );
    });

    test('a 401 is an UnauthorizedFailure with the support code', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(
          envelope('unauthorized', message: 'Session expired', correlationId: 'corr-401'),
          statusCode: 401,
        ),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/me'),
        throwsA(
          isA<UnauthorizedFailure>()
              .having((AppFailure f) => f.correlationId, 'correlationId', 'corr-401')
              .having((AppFailure f) => f.message, 'message', 'Session expired'),
        ),
      );
    });

    test('a 401 keeps the attempts the OTP verify counted', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(<String, Object?>{
          'code': 'invalid_code',
          'message': 'Invalid or expired code',
          'attemptsLeft': 3,
        }, statusCode: 401),
      );

      await expectLater(
        http.dio.post<Map<String, Object?>>(
          '/v1/auth/otp/verify',
          options: Options(extra: <String, Object?>{Idempotency.skipKey: true}),
        ),
        throwsA(
          isA<UnauthorizedFailure>().having(
            (UnauthorizedFailure f) => f.attemptsLeft,
            'attemptsLeft',
            3,
          ),
        ),
      );
    });

    test('a 429 keeps the business code that limited the route', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(
          envelope('otp_locked'),
          statusCode: 429,
          headers: <String, List<String>>{
            'retry-after': <String>['60'],
          },
        ),
      );

      await expectLater(
        http.dio.post<Map<String, Object?>>(
          '/v1/auth/otp/verify',
          options: Options(extra: <String, Object?>{Idempotency.skipKey: true}),
        ),
        throwsA(
          isA<RateLimitedFailure>()
              .having((RateLimitedFailure f) => f.businessCode, 'businessCode', 'otp_locked')
              .having(
                (RateLimitedFailure f) => f.retryAfter,
                'retryAfter',
                const Duration(seconds: 60),
              ),
        ),
      );
    });

    test('a 403 keeps the permission the server named', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(
          envelope('forbidden', details: <String, Object?>{'permission': 'sales:void'}),
          statusCode: 403,
        ),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/orders/o-1'),
        throwsA(
          isA<ForbiddenFailure>().having(
            (ForbiddenFailure f) => f.permission,
            'permission',
            Permission.salesVoid,
          ),
        ),
      );
    });

    test('a 404 is a NotFoundFailure', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(envelope('not_found'), statusCode: 404),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/me'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('a 409 distinguishes a version conflict from work in progress', () async {
      for (final (String code, ConflictReason reason) in <(String, ConflictReason)>[
        ('version_conflict', ConflictReason.versionConflict),
        ('request_in_progress', ConflictReason.inProgress),
      ]) {
        final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
          responder: (_) => jsonResponse(envelope(code), statusCode: 409),
        );

        await expectLater(
          http.dio.patch<Map<String, Object?>>(
            '/v1/invoices/i-1',
            options: Options(extra: <String, Object?>{Idempotency.extraKey: 'patch-key-1'}),
          ),
          throwsA(isA<ConflictFailure>().having((ConflictFailure f) => f.reason, 'reason', reason)),
        );
      }
    });

    test('a 409 key conflict is a business refusal, not a version conflict', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(envelope('key_conflict'), statusCode: 409),
      );

      await expectLater(
        http.dio.post<Map<String, Object?>>(
          '/v1/orders',
          options: Options(extra: <String, Object?>{Idempotency.extraKey: 'order-123-key'}),
        ),
        throwsA(
          isA<BusinessFailure>().having(
            (BusinessFailure f) => f.businessCode,
            'code',
            'key_conflict',
          ),
        ),
      );
    });

    test('a 422 with issues groups messages by path', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(
          envelope(
            'body_validation',
            details: <String, Object?>{
              'issues': <Object?>[
                <String, Object?>{
                  'path': 'lines.0.quantity',
                  'code': 'too_small',
                  'message': 'must be greater than 0',
                },
                <String, Object?>{
                  'path': 'lines.0.quantity',
                  'code': 'too_big',
                  'message': 'at most 10',
                },
                <String, Object?>{
                  'path': 'currency',
                  'code': 'invalid',
                  'message': 'is not a currency',
                },
              ],
            },
          ),
          statusCode: 422,
        ),
      );

      await expectLater(
        http.dio.post<Map<String, Object?>>(
          '/v1/orders',
          options: Options(extra: <String, Object?>{Idempotency.extraKey: 'order-123-key'}),
        ),
        throwsA(
          isA<ValidationFailure>()
              .having(
                (ValidationFailure f) => f.fieldErrors['lines.0.quantity'],
                'quantity messages',
                <String>['must be greater than 0', 'at most 10'],
              )
              .having(
                (ValidationFailure f) => f.fieldErrors['currency'],
                'currency messages',
                <String>['is not a currency'],
              ),
        ),
      );
    });

    test('a 422 business refusal without issues keeps its code', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(envelope('insufficient_stock'), statusCode: 422),
      );

      await expectLater(
        http.dio.post<Map<String, Object?>>(
          '/v1/orders',
          options: Options(extra: <String, Object?>{Idempotency.extraKey: 'order-123-key'}),
        ),
        throwsA(
          isA<BusinessFailure>().having(
            (BusinessFailure f) => f.businessCode,
            'code',
            'insufficient_stock',
          ),
        ),
      );
    });

    test('a 400 body validation is a ValidationFailure', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(
          envelope(
            'body_validation',
            details: <String, Object?>{
              'issues': <Object?>[
                <String, Object?>{'path': 'email', 'message': 'must be an e-mail'},
              ],
            },
          ),
          statusCode: 400,
        ),
      );

      await expectLater(
        http.dio.post<Map<String, Object?>>(
          '/v1/auth/otp/request',
          options: Options(extra: <String, Object?>{Idempotency.extraKey: 'otp-request-1'}),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('a 429 carries Retry-After', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(
          envelope('rate_limited'),
          statusCode: 429,
          headers: <String, List<String>>{
            'retry-after': <String>['30'],
          },
        ),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/config'),
        throwsA(
          isA<RateLimitedFailure>().having(
            (RateLimitedFailure f) => f.retryAfter,
            'retryAfter',
            const Duration(seconds: 30),
          ),
        ),
      );
    });

    test('a 5xx is a ServerFailure', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(envelope('internal_error'), statusCode: 500),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/config'),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('a malformed JSON body is an UnknownFailure, not a crash', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => ResponseBody.fromString(
          '{not json',
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/config'),
        throwsA(
          isA<UnknownFailure>().having(
            (UnknownFailure f) => f.message,
            'message',
            contains('JSON'),
          ),
        ),
      );
    });

    test('a connection error is a NetworkFailure', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (RequestOptions request) =>
            throw DioException.connectionError(requestOptions: request, reason: 'refused'),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/config'),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('a cancelled request is an UnknownFailure, never retried', () async {
      var calls = 0;
      final cancelToken = CancelToken();
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
        maxAttempts: 3,
        responder: (RequestOptions request) {
          calls++;
          cancelToken.cancel('the screen closed');
          return jsonResponse(<String, Object?>{'/v1/config': 'x'}, statusCode: 200);
        },
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/config', cancelToken: cancelToken),
        throwsA(isA<UnknownFailure>()),
      );
      expect(adapter.requests, hasLength(1));
      expect(calls, 1);
    });
  });

  group('logging', () {
    test('logs the outcome without headers or bodies', () async {
      final (:http, adapter: _, :logger, sleeps: _) = buildHttp(
        token: 'super-secret-token',
        responder: (_) => jsonResponse(<String, Object?>{'ok': true}),
      );

      await http.dio.post<Map<String, Object?>>(
        '/v1/auth/otp/verify',
        data: <String, Object?>{'email': 'user@example.com', 'code': '123456'},
        options: Options(extra: <String, Object?>{Idempotency.extraKey: 'otp-verify-key'}),
      );

      final String rendered = logger.records
          .map(
            (r) =>
                '${r.level.name} ${r.message} '
                '${jsonEncode(r.fields ?? const <String, Object?>{})} ${r.correlationId}',
          )
          .join('\n');

      expect(logger.records, hasLength(1));
      expect(logger.records.single.level, LogLevel.debug);
      expect(logger.records.single.message, contains('POST /v1/auth/otp/verify'));
      expect(logger.records.single.fields?['status'], 200);
      expect(rendered, isNot(contains('super-secret-token')));
      expect(rendered, isNot(contains('123456')));
      expect(rendered, isNot(contains('user@example.com')));
    });

    test('a failure is logged once at warning with its code and support code', () async {
      final (:http, adapter: _, :logger, sleeps: _) = buildHttp(
        responder: (_) =>
            jsonResponse(envelope('not_found', correlationId: 'corr-404'), statusCode: 404),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/me'),
        throwsA(isA<NotFoundFailure>()),
      );

      expect(logger.records, hasLength(1));
      expect(logger.records.single.level, LogLevel.warning);
      expect(logger.records.single.message, contains('not_found'));
      expect(logger.records.single.correlationId, 'corr-404');
    });

    test('a server failure logs at error', () async {
      final (:http, adapter: _, :logger, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(envelope('internal_error'), statusCode: 500),
      );

      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/config'),
        throwsA(isA<ServerFailure>()),
      );

      expect(logger.records.single.level, LogLevel.error);
    });
  });

  group('rate deviation warning', () {
    test('is surfaced as an event with both rates as strings', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(
          <String, Object?>{'ok': true},
          headers: <String, List<String>>{
            RateDeviationInterceptor.header: <String>[
              'USD 16000 vs official 14500 (10.34% off, limit 5%)',
            ],
          },
        ),
      );

      final Future<RateDeviationWarning> event = http.rateDeviationWarnings.first;
      await http.dio.post<Map<String, Object?>>(
        '/v1/payments/cash-sale',
        options: Options(extra: <String, Object?>{Idempotency.extraKey: 'payment-key-1'}),
      );
      final RateDeviationWarning warning = await event;

      expect(warning.raw, 'USD 16000 vs official 14500 (10.34% off, limit 5%)');
      expect(warning.currency, 'USD');
      expect(warning.rate, '16000');
      expect(warning.officialRate, '14500');
      expect(warning.deviationPercent, '10.34');
      expect(warning.limitPercent, '5');
    });

    test('a differently worded header is kept raw instead of being lost', () async {
      final warning = RateDeviationWarning.parse('EUR rate looks unusual');

      expect(warning.raw, 'EUR rate looks unusual');
      expect(warning.currency, isNull);
      expect(warning.rate, isNull);
    });

    test('a response without the header emits nothing', () async {
      final (:http, adapter: _, logger: _, sleeps: _) = buildHttp();
      var events = 0;
      final StreamSubscription<RateDeviationWarning> subscription = http.rateDeviationWarnings
          .listen((_) => events++);

      await http.dio.get<Map<String, Object?>>('/v1/config');
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(events, 0);
    });
  });

  group('parseRetryAfter', () {
    test('reads seconds and HTTP dates', () {
      expect(parseRetryAfter('30'), const Duration(seconds: 30));
      expect(parseRetryAfter(null), isNull);
      expect(parseRetryAfter('soon'), isNull);
      expect(parseRetryAfter('-5'), isNull);

      final now = DateTime.utc(2026, 12, 6, 10);
      final DateTime at = now.add(const Duration(minutes: 2));
      final String header =
          '${_weekday(at.weekday)}, ${at.day.toString().padLeft(2, '0')} '
          '${_month(at.month)} ${at.year} ${at.hour.toString().padLeft(2, '0')}:'
          '${at.minute.toString().padLeft(2, '0')}:${at.second.toString().padLeft(2, '0')} GMT';
      expect(parseRetryAfter(header, clock: () => now), const Duration(minutes: 2));
    });
  });
}

const List<String> _weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _weekday(int day) => _weekdays[day - 1];
String _month(int month) => _months[month - 1];
