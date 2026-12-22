import 'dart:async';
import 'dart:convert';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../http/auth_header_interceptor.dart';
import '../http/retry_interceptor.dart';
import 'system_config.dart';
import 'system_config_store.dart';

/// Reads `GET /v1/config` once per session and keeps it.
///
/// The route is public and changes only with a deployment, so:
/// * the successful body is cached in memory for [maxAge];
/// * the same record is persisted through [store] (encrypted on disk) with its
///   `ETag`, so a cold start can open offline and revalidate with
///   `If-None-Match` when the network returns;
/// * a `304` reuses the cached body — the deployment pays for two bytes when
///   nothing changed.
final class SystemConfigClient {
  SystemConfigClient({
    required this.dio,
    this.maxAge = const Duration(hours: 12),
    this.store,
    this.logger = const NoopLogger(),
    DateTime Function()? clock,
    Duration timeout = defaultTimeout,
  }) : timeout = SystemConfigClient._checkedTimeout(timeout),
       _clock = clock ?? DateTime.now;

  /// The timeout applied to the bootstrap `GET /v1/config` call.
  ///
  /// It is deliberately shorter than the transport's 30 s receive timeout:
  /// startup must not hold the splash screen for half a minute on a
  /// black-holed network. The read is not retried either (see
  /// [RetryInterceptor.skipKey]), so the worst case is one timeout rather than
  /// several attempts plus backoff.
  static const Duration defaultTimeout = Duration(seconds: 8);

  /// How long the bootstrap `GET /v1/config` call may take per phase.
  final Duration timeout;

  /// The `/v1` client this reads through; its `baseUrl` must be the origin.
  final Dio dio;

  /// How long a cached configuration is trusted before it is revalidated.
  final Duration maxAge;

  /// The durable cache; absent keeps the old in-memory behaviour.
  final SystemConfigStore? store;

  /// Where a cache read or write failure is reported.
  final BkdashLogger logger;

  final DateTime Function() _clock;

  /// The version of the persisted record; a later format bumps it.
  static const int _recordVersion = 1;

  SystemConfig? _cached;
  Map<String, Object?>? _cachedBody;
  String? _etag;
  DateTime? _validatedAt;

  /// The configuration for this session.
  ///
  /// Concurrent callers share one request: the second caller awaits the first
  /// one instead of starting a duplicate.
  Future<SystemConfig>? _inFlight;

  /// The one disk read of this process; failures are handled inside it.
  Future<void>? _diskLoad;

  static Duration _checkedTimeout(Duration value) {
    if (value <= Duration.zero) {
      throw ArgumentError.value(value, 'timeout', 'must be greater than zero');
    }
    return value;
  }

  Future<SystemConfig> load({bool forceRefresh = false}) async {
    await _ensureDiskLoaded();

    final cached = _cached;
    if (!forceRefresh && cached != null && !_isStale()) return cached;

    try {
      return await (_inFlight ??= _fetch().whenComplete(() => _inFlight = null));
    } on SystemConfigException {
      // The last-known configuration lets an offline cold start reach the
      // gate instead of the startup-error screen. A stale body is still better
      // than no screen; the next online load revalidates it with its ETag.
      final fallback = _cached;
      if (fallback != null) return fallback;
      rethrow;
    }
  }

  /// Forgets the body and its validator; the next [load] revalidates cold.
  void clearCache() {
    _cached = null;
    _cachedBody = null;
    _etag = null;
    _validatedAt = null;
    unawaited(_clearDisk());
  }

  bool _isStale() {
    final validatedAt = _validatedAt;
    if (validatedAt == null) return true;
    return _clock().difference(validatedAt) >= maxAge;
  }

  Future<void> _ensureDiskLoaded() => _diskLoad ??= _readDisk();

  Future<void> _readDisk() async {
    final store = this.store;
    if (store == null || _cached != null) return;
    try {
      final raw = await store.read();
      if (raw == null) return;

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('the cached system configuration is not an object');
      }
      if (decoded['version'] != _recordVersion) {
        throw FormatException(
          'the cached system configuration is version ${decoded['version']}, not $_recordVersion',
        );
      }
      final body = decoded['body'];
      if (body is! Map<String, Object?>) {
        throw const FormatException('the cached system configuration has no body');
      }
      final rawValidatedAt = decoded['validatedAt'];
      final validatedAt = rawValidatedAt is String ? DateTime.tryParse(rawValidatedAt) : null;
      if (validatedAt == null) {
        throw const FormatException('the cached system configuration has no validation time');
      }

      // Re-parse through the contract: a body a newer/older build wrote in a
      // shape this build cannot use must not reach the gate.
      final parsed = SystemConfig.fromJson(body);
      final etag = decoded['etag'];

      _cached = parsed;
      _cachedBody = body;
      _etag = etag is String ? etag : null;
      _validatedAt = validatedAt.toUtc();
    } on Object catch (error, stackTrace) {
      // A corrupt, unreadable or undecryptable row is dropped; the network
      // refills it. The launch is not blocked by the cache.
      logger.log(
        LogLevel.warning,
        'the cached system configuration could not be read; asking the server',
        error: error,
        stackTrace: stackTrace,
      );
      await _clearDisk();
    }
  }

  Future<void> _persist() async {
    final store = this.store;
    final body = _cachedBody;
    final validatedAt = _validatedAt;
    if (store == null || body == null || validatedAt == null) return;
    try {
      await store.write(
        jsonEncode(<String, Object?>{
          'version': _recordVersion,
          'validatedAt': validatedAt.toUtc().toIso8601String(),
          'etag': _etag,
          'body': body,
        }),
      );
    } on Object catch (error, stackTrace) {
      // The memory copy still serves this session; a full disk or a locked
      // keystore must not turn a successful config read into a failure.
      logger.log(
        LogLevel.warning,
        'the system configuration could not be persisted; using the memory copy',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _clearDisk() async {
    final store = this.store;
    if (store == null) return;
    try {
      await store.delete();
    } on Object catch (error, stackTrace) {
      logger.log(
        LogLevel.warning,
        'the cached system configuration could not be cleared',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<SystemConfig> _fetch() async {
    final etag = _etag;
    final Response<Map<String, Object?>> response;
    try {
      response = await dio.get<Map<String, Object?>>(
        '/v1/config',
        options: Options(
          connectTimeout: timeout,
          receiveTimeout: timeout,
          sendTimeout: timeout,
          headers: {'If-None-Match': ?etag},
          // The route is public: a fresh install has no session yet, and asking
          // the session for a token would reject the request before it left.
          extra: <String, Object?>{
            AuthHeaderInterceptor.skipKey: true,
            // One short timeout bounds startup; the startup error screen is
            // the user's retry, not a hidden second wait behind the splash.
            RetryInterceptor.skipKey: true,
          },
          // `304 Not Modified` is the happy path of a revalidation, not a failure.
          validateStatus: (status) => status != null && (status < 300 || status == 304),
        ),
      );
    } on DioException catch (error) {
      throw SystemConfigException('GET /v1/config failed: ${error.message}', error);
    } on AppFailure catch (error) {
      // Through BkdashHttp the stack has already classified the failure; this
      // client still reports it as bootstrap configuration, with the cause kept.
      throw SystemConfigException('GET /v1/config failed: ${error.code}', error);
    }

    final cached = _cached;
    if (response.statusCode == 304) {
      if (cached == null) {
        // A 304 without a body to reuse is a server bug; ask for the body next
        // time rather than caching nothing.
        _etag = null;
        throw const SystemConfigException('GET /v1/config answered 304 without a cached body');
      }
      _validatedAt = _clock();
      await _persist();
      return cached;
    }

    final body = response.data;
    if (body == null) {
      throw const SystemConfigException('GET /v1/config returned an empty body');
    }

    final SystemConfig parsed;
    try {
      parsed = SystemConfig.fromJson(body);
    } on FormatException catch (error) {
      throw SystemConfigException('GET /v1/config does not match the contract: ${error.message}');
    }

    _cached = parsed;
    _cachedBody = body;
    _etag = response.headers.value('etag');
    _validatedAt = _clock();
    await _persist();
    return parsed;
  }
}

/// Whatever went wrong while reading the bootstrap configuration.
final class SystemConfigException implements Exception {
  const SystemConfigException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'SystemConfigException: $message';
}
