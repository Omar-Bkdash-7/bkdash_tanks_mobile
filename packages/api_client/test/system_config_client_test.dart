import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/http_support.dart';

/// The real contract body, as the gateway serves it (M7.9).
Map<String, Object?> configBody() => <String, Object?>{
  'apiVersion': 'v1',
  'contractVersion': '2026-11-30.1',
  'baseCurrency': 'USD',
  'secondaryCurrency': 'SYP',
  'currencies': ['USD', 'SYP'],
  'factoryTimezone': 'Asia/Damascus',
  'money': {'amountDecimals': 2, 'priceDecimals': 6, 'quantityDecimals': 3},
  'pagination': {'defaultLimit': 50, 'maxLimit': 200},
  'auth': {'accessTokenTtlSeconds': 900, 'otpResendIntervalSeconds': 60},
  'orderStates': {
    'draft': {
      'customer': ['confirm', 'cancel'],
      'staff': ['confirm'],
    },
  },
};

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.responder);

  final Future<ResponseBody> Function(RequestOptions options) responder;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return responder(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body, {int status = 200, String? etag = '"config-1"'}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
        if (etag != null) 'etag': [etag],
      },
    );

({SystemConfigClient client, _FakeAdapter adapter}) build(
  Future<ResponseBody> Function(RequestOptions options) responder, {
  DateTime Function()? clock,
  Duration timeout = SystemConfigClient.defaultTimeout,
}) {
  final adapter = _FakeAdapter(responder);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.bkdash.example'))..httpClientAdapter = adapter;
  return (
    client: SystemConfigClient(
      dio: dio,
      clock: clock,
      maxAge: const Duration(hours: 1),
      timeout: timeout,
    ),
    adapter: adapter,
  );
}

({SystemConfigClient client, _FakeAdapter adapter}) buildStored(
  Future<ResponseBody> Function(RequestOptions options) responder, {
  required SystemConfigStore store,
  DateTime Function()? clock,
  Duration timeout = SystemConfigClient.defaultTimeout,
  BkdashLogger logger = const NoopLogger(),
}) {
  final adapter = _FakeAdapter(responder);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.bkdash.example'))..httpClientAdapter = adapter;
  return (
    client: SystemConfigClient(
      dio: dio,
      clock: clock,
      maxAge: const Duration(hours: 1),
      store: store,
      logger: logger,
      timeout: timeout,
    ),
    adapter: adapter,
  );
}

/// The disk store a test keeps in memory.
final class _MemoryStore implements SystemConfigStore {
  String? value;
  int writes = 0;
  int deletes = 0;
  bool failWrite = false;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async {
    if (failWrite) throw StateError('disk full');
    writes++;
    this.value = value;
  }

  @override
  Future<void> delete() async {
    deletes++;
    value = null;
  }
}

void main() {
  group('SystemConfig.fromJson', () {
    test('parses the whole body', () {
      final config = SystemConfig.fromJson(configBody());

      expect(config.apiVersion, 'v1');
      expect(config.currencies, ['USD', 'SYP']);
      expect(config.money.priceDecimals, 6);
      expect(config.pagination.maxLimit, 200);
      expect(config.accessTokenTtlSeconds, 900);
      expect(config.otpResendIntervalSeconds, 60);
      expect(config.orderStates['draft']!.customer, ['confirm', 'cancel']);
    });

    test('reads the optional update fields; absent means no gate', () {
      final withFields = configBody()
        ..['minAppVersion'] = '1.4.0'
        ..['latestAppVersion'] = '1.6.0';
      final config = SystemConfig.fromJson(withFields);

      expect(config.minAppVersion, '1.4.0');
      expect(config.latestAppVersion, '1.6.0');
      expect(SystemConfig.fromJson(configBody()).minAppVersion, isNull);

      final bad = configBody()..['minAppVersion'] = 4;
      expect(() => SystemConfig.fromJson(bad), throwsFormatException);
    });

    test('reads an optional legal block; absent or empty hides the links', () {
      final withLegal = configBody()
        ..['legal'] = <String, Object?>{
          'termsUrl': 'https://bkdash.example/terms',
          'privacyUrl': 'https://bkdash.example/privacy',
        };
      final config = SystemConfig.fromJson(withLegal);

      expect(config.legal?.terms, Uri.parse('https://bkdash.example/terms'));
      expect(config.legal?.privacy, Uri.parse('https://bkdash.example/privacy'));
      expect(SystemConfig.fromJson(configBody()).legal, isNull);

      final empty = configBody()..['legal'] = <String, Object?>{'termsUrl': '  '};
      expect(SystemConfig.fromJson(empty).legal, isNull);
    });

    test('reads the optional OTP length; absent means no auto-submit', () {
      final withLength = configBody()
        ..['auth'] = <String, Object?>{
          'accessTokenTtlSeconds': 900,
          'otpResendIntervalSeconds': 60,
          'otpCodeLength': 6,
        };
      expect(SystemConfig.fromJson(withLength).otpCodeLength, 6);
      expect(SystemConfig.fromJson(configBody()).otpCodeLength, isNull);

      for (final bad in <Object?>[3, 11, '6']) {
        final body = configBody()
          ..['auth'] = <String, Object?>{
            'accessTokenTtlSeconds': 900,
            'otpResendIntervalSeconds': 60,
            'otpCodeLength': bad,
          };
        expect(() => SystemConfig.fromJson(body), throwsFormatException, reason: '$bad');
      }
    });

    test('reads an optional support block; absent or empty hides the contact', () {
      final withSupport = configBody()
        ..['support'] = <String, Object?>{
          'phone': '+963 11 123 4567',
          'email': 'sales@bkdash.example',
        };
      final config = SystemConfig.fromJson(withSupport);

      expect(config.support?.phone, '+963111234567');
      expect(config.support?.email, 'sales@bkdash.example');
      expect(SystemConfig.fromJson(configBody()).support, isNull);

      final empty = configBody()..['support'] = <String, Object?>{'phone': '  '};
      expect(SystemConfig.fromJson(empty).support, isNull);
    });

    test('a support phone and email must be usable', () {
      for (final phone in <Object?>['abc', '123', '+963 11 123 4567 ext 2', 5]) {
        final bad = configBody()..['support'] = <String, Object?>{'phone': phone};
        expect(() => SystemConfig.fromJson(bad), throwsFormatException, reason: '$phone');
      }
      for (final email in <Object?>['not-an-email', 'a@b', 'a b@c.test', 5]) {
        final bad = configBody()..['support'] = <String, Object?>{'email': email};
        expect(() => SystemConfig.fromJson(bad), throwsFormatException, reason: '$email');
      }
    });

    test('a legal URL must be absolute http(s)', () {
      for (final url in <Object?>['not a url', '/terms', 'javascript:alert(1)', 'ftp://x.test/t']) {
        final bad = configBody()..['legal'] = <String, Object?>{'termsUrl': url};
        expect(() => SystemConfig.fromJson(bad), throwsFormatException, reason: '$url');
      }
    });

    test('names the offending path when a required field is missing', () {
      final body = configBody()..remove('pagination');
      expect(() => SystemConfig.fromJson(body), throwsFormatException);

      final shortCurrencies = configBody()..['currencies'] = ['USD'];
      expect(
        () => SystemConfig.fromJson(shortCurrencies),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('two'))),
      );

      final badMoney = configBody()..['money'] = {'amountDecimals': '2'};
      expect(
        () => SystemConfig.fromJson(badMoney),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('money'))),
      );

      final noResend = jsonDecode(jsonEncode(configBody())) as Map<String, Object?>;
      noResend['auth'] = {'accessTokenTtlSeconds': 900};
      expect(
        SystemConfig.fromJson(noResend).otpResendIntervalSeconds,
        60,
        reason: 'an absent field is a gateway older than it, and its auth enforced 60 s',
      );

      final badTransition = jsonDecode(jsonEncode(configBody())) as Map<String, Object?>;
      badTransition['orderStates'] = {
        'draft': {
          'customer': ['approve'],
          'staff': <String>[],
        },
      };
      expect(() => SystemConfig.fromJson(badTransition), throwsFormatException);
    });
  });

  group('model details', () {
    test('every value object prints itself, so a log is readable', () {
      final config = SystemConfig.fromJson(configBody());

      expect(config.toString(), contains('USD/SYP'));
      expect(config.money.toString(), contains('price: 6'));
      expect(config.pagination.toString(), contains('max: 200'));
      expect(config.orderStates['draft'].toString(), contains('customer'));
      expect(
        const LegalLinks(terms: null).toString(),
        contains('terms: null'),
        reason: 'a log names which half a deployment publishes',
      );
      expect(const SupportContact(phone: '+963111234567').toString(), contains('+963111234567'));
      expect(const SystemConfigException('boom').toString(), 'SystemConfigException: boom');
    });

    test('a transition must be a list of known actions', () {
      final notAList = jsonDecode(jsonEncode(configBody())) as Map<String, Object?>;
      notAList['orderStates'] = {
        'draft': {'customer': 'confirm', 'staff': <String>[]},
      };
      expect(() => SystemConfig.fromJson(notAList), throwsFormatException);
    });

    test('a blank string, a non-list currency and a non-object money block are rejected', () {
      Map<String, Object?> body() => jsonDecode(jsonEncode(configBody())) as Map<String, Object?>;

      final blank = body()..['factoryTimezone'] = '';
      expect(() => SystemConfig.fromJson(blank), throwsFormatException);

      final currencies = body()..['currencies'] = 'USD';
      expect(() => SystemConfig.fromJson(currencies), throwsFormatException);

      final money = body()..['money'] = 'amount';
      expect(() => SystemConfig.fromJson(money), throwsFormatException);
    });
  });

  group('SystemConfigClient', () {
    test('uses the short bootstrap timeout and never retries', () async {
      final (:client, :adapter) = build((_) async => _json(configBody()));

      await client.load();

      final request = adapter.requests.single;
      expect(request.connectTimeout, SystemConfigClient.defaultTimeout);
      expect(request.receiveTimeout, SystemConfigClient.defaultTimeout);
      expect(request.sendTimeout, SystemConfigClient.defaultTimeout);
      expect(request.extra[AuthHeaderInterceptor.skipKey], isTrue);
      expect(request.extra[RetryInterceptor.skipKey], isTrue);
      expect(SystemConfigClient.defaultTimeout, lessThan(const Duration(seconds: 10)));
    });

    test('honours a configurable bootstrap timeout', () async {
      final (:client, :adapter) = build(
        (_) async => _json(configBody()),
        timeout: const Duration(seconds: 3),
      );

      await client.load();

      final request = adapter.requests.single;
      expect(request.connectTimeout, const Duration(seconds: 3));
      expect(request.receiveTimeout, const Duration(seconds: 3));
      expect(request.sendTimeout, const Duration(seconds: 3));
    });

    test('refuses a non-positive bootstrap timeout', () {
      final dio = Dio(BaseOptions(baseUrl: 'https://api.bkdash.example'));

      expect(() => SystemConfigClient(dio: dio, timeout: Duration.zero), throwsArgumentError);
      expect(
        () => SystemConfigClient(dio: dio, timeout: const Duration(seconds: -1)),
        throwsArgumentError,
      );
    });

    test('a timed-out bootstrap read is not retried', () async {
      final (:http, :adapter, logger: _, :sleeps) = buildHttp(
        maxAttempts: 3,
        responder: (RequestOptions request) => throw DioException.connectionTimeout(
          timeout: const Duration(seconds: 8),
          requestOptions: request,
        ),
      );
      addTearDown(http.dispose);
      final client = SystemConfigClient(dio: http.dio);

      await expectLater(client.load(), throwsA(isA<SystemConfigException>()));

      expect(adapter.requests, hasLength(1));
      expect(sleeps, isEmpty);
    });

    test('a signed-out app can read the public configuration', () async {
      // Bootstrap runs before there is a session. The auth interceptor must not
      // reject the public read just because the session has no token yet.
      final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
        responder: (_) => jsonResponse(configBody()),
        accessToken: () async => throw const UnauthorizedFailure(message: 'there is no session'),
      );
      final client = SystemConfigClient(dio: http.dio);

      final config = await client.load();

      expect(config.currencies, ['USD', 'SYP']);
      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('fetches once, then serves the cache without another request', () async {
      final (:client, :adapter) = build((_) async => _json(configBody()));

      final first = await client.load();
      final second = await client.load();

      expect(adapter.requests, hasLength(1));
      expect(second, same(first));
      expect(adapter.requests.single.uri.toString(), 'https://api.bkdash.example/v1/config');
      expect(adapter.requests.single.headers.containsKey('If-None-Match'), isFalse);
    });

    test('revalidates with the ETag and reuses the body on 304', () async {
      var now = DateTime.utc(2026, 11, 30, 8);
      final (:client, :adapter) = build(
        (options) async => options.headers['If-None-Match'] == '"config-1"'
            ? _json(<String, Object?>{}, status: 304, etag: null)
            : _json(configBody()),
        clock: () => now,
      );

      final first = await client.load();
      now = now.add(const Duration(hours: 2));
      final second = await client.load();

      expect(adapter.requests, hasLength(2));
      expect(adapter.requests.last.headers['If-None-Match'], '"config-1"');
      expect(second, same(first));
    });

    test('a 304 refreshes the freshness window', () async {
      var now = DateTime.utc(2026, 11, 30, 8);
      final (:client, :adapter) = build(
        (options) async => options.headers.containsKey('If-None-Match')
            ? _json(<String, Object?>{}, status: 304, etag: null)
            : _json(configBody()),
        clock: () => now,
      );

      await client.load();
      now = now.add(const Duration(minutes: 50));
      await client.load(); // revalidate, 304, window restarts
      now = now.add(const Duration(minutes: 50));
      await client.load(); // still inside the window: no request

      expect(adapter.requests, hasLength(2));
    });

    test('forceRefresh ignores a fresh cache', () async {
      final (:client, :adapter) = build((_) async => _json(configBody()));

      await client.load();
      await client.load(forceRefresh: true);

      expect(adapter.requests, hasLength(2));
    });

    test('concurrent callers share one request', () async {
      final (:client, :adapter) = build((_) async => _json(configBody()));

      await Future.wait([client.load(), client.load(), client.load()]);

      expect(adapter.requests, hasLength(1));
    });

    test('a contract drift is reported, not cached', () async {
      final (:client, :adapter) = build(
        (options) async => _json(
          options.headers.containsKey('If-None-Match')
              ? <String, Object?>{}
              : (configBody()..remove('money')),
          status: options.headers.containsKey('If-None-Match') ? 304 : 200,
        ),
      );

      await expectLater(client.load(), throwsA(isA<SystemConfigException>()));
      await expectLater(client.load(), throwsA(isA<SystemConfigException>()));
      expect(adapter.requests, hasLength(2));
    });

    test('clearCache forces a cold revalidation without a validator', () async {
      final (:client, :adapter) = build((_) async => _json(configBody()));

      await client.load();
      client.clearCache();
      await client.load();

      expect(adapter.requests, hasLength(2));
      expect(adapter.requests.last.headers.containsKey('If-None-Match'), isFalse);
    });

    test('a 304 with nothing cached is an error', () async {
      final (:client, adapter: _) = build(
        (_) async => _json(<String, Object?>{}, status: 304, etag: null),
      );

      await expectLater(
        client.load(),
        throwsA(
          isA<SystemConfigException>().having((error) => error.message, 'message', contains('304')),
        ),
      );
    });

    test('a network failure surfaces as SystemConfigException, not a raw DioException', () async {
      final (:client, adapter: _) = build(
        (options) async => throw DioException.connectionError(
          requestOptions: options,
          reason: 'connection refused',
        ),
      );

      await expectLater(
        client.load(),
        throwsA(isA<SystemConfigException>().having((e) => e.cause, 'cause', isA<DioException>())),
      );
    });

    test('persists the fetched body and its ETag to the store', () async {
      final store = _MemoryStore();
      final (:client, adapter: _) = buildStored((_) async => _json(configBody()), store: store);

      await client.load();

      final decoded = jsonDecode(store.value!) as Map<String, Object?>;
      expect(decoded['version'], 1);
      expect(decoded['etag'], '"config-1"');
      expect((decoded['body']! as Map<String, Object?>)['contractVersion'], '2026-11-30.1');
    });

    test('a fresh disk cache opens a cold start offline without a request', () async {
      final store = _MemoryStore();
      final now = DateTime.utc(2026, 11, 30, 8);
      final (client: first, adapter: _) = buildStored(
        (_) async => _json(configBody()),
        store: store,
        clock: () => now,
      );
      final firstConfig = await first.load();

      final (client: second, adapter: offline) = buildStored(
        (options) async =>
            throw DioException.connectionError(requestOptions: options, reason: 'offline'),
        store: store,
        clock: () => now.add(const Duration(minutes: 10)),
      );
      final secondConfig = await second.load();

      expect(offline.requests, isEmpty, reason: 'the disk body is inside maxAge');
      expect(secondConfig.contractVersion, firstConfig.contractVersion);
      expect(secondConfig.currencies, firstConfig.currencies);
    });

    test('a stale disk cache revalidates with its ETag and persists a 304', () async {
      final store = _MemoryStore();
      var now = DateTime.utc(2026, 11, 30, 8);
      final (client: first, adapter: _) = buildStored(
        (_) async => _json(configBody()),
        store: store,
        clock: () => now,
      );
      await first.load();

      now = now.add(const Duration(hours: 2));
      final (client: second, adapter: adapter) = buildStored(
        (options) async => options.headers['If-None-Match'] == '"config-1"'
            ? _json(<String, Object?>{}, status: 304, etag: null)
            : _json(configBody(), etag: null),
        store: store,
        clock: () => now,
      );
      final config = await second.load();

      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.headers['If-None-Match'], '"config-1"');
      expect(config.contractVersion, '2026-11-30.1');
      final decoded = jsonDecode(store.value!) as Map<String, Object?>;
      expect(decoded['validatedAt'], now.toUtc().toIso8601String());
      expect(decoded['etag'], '"config-1"');
    });

    test('an offline cold start falls back to the last-known disk body', () async {
      final store = _MemoryStore();
      var now = DateTime.utc(2026, 11, 30, 8);
      final (client: first, adapter: _) = buildStored(
        (_) async => _json(configBody()),
        store: store,
        clock: () => now,
      );
      await first.load();

      now = now.add(const Duration(hours: 2));
      final (client: second, adapter: offline) = buildStored(
        (options) async =>
            throw DioException.connectionError(requestOptions: options, reason: 'offline'),
        store: store,
        clock: () => now,
      );
      final config = await second.load();

      expect(offline.requests, hasLength(1));
      expect(offline.requests.single.headers['If-None-Match'], '"config-1"');
      expect(config.contractVersion, '2026-11-30.1');
      expect(config.money.priceDecimals, 6);
    });

    test('a corrupt disk record is dropped and reported, never trusted', () async {
      final store = _MemoryStore()..value = 'not a config record';
      final logger = MemoryLogger();
      final (:client, adapter: _) = buildStored(
        (options) async =>
            throw DioException.connectionError(requestOptions: options, reason: 'offline'),
        store: store,
        logger: logger,
      );

      await expectLater(client.load(), throwsA(isA<SystemConfigException>()));

      expect(store.value, isNull, reason: 'the unreadable row is removed');
      expect(logger.records.map((record) => record.level), contains(LogLevel.warning));
    });

    test('a storage write failure does not fail a successful load', () async {
      final store = _MemoryStore()..failWrite = true;
      final logger = MemoryLogger();
      final (:client, adapter: _) = buildStored(
        (_) async => _json(configBody()),
        store: store,
        logger: logger,
      );

      final config = await client.load();

      expect(config.currencies, ['USD', 'SYP']);
      expect(store.value, isNull);
      expect(logger.records.map((record) => record.level), contains(LogLevel.warning));
    });

    test('clearCache removes the persisted record as well', () async {
      final store = _MemoryStore();
      final (:client, adapter: _) = buildStored((_) async => _json(configBody()), store: store);
      await client.load();
      expect(store.value, isNotNull);

      client.clearCache();
      await Future<void>.delayed(Duration.zero);

      expect(store.value, isNull);
    });
  });
}
