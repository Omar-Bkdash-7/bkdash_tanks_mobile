import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../http/auth_header_interceptor.dart';
import 'system_config.dart';

/// Reads `GET /v1/config` once per session and keeps it.
///
/// The route is public and changes only with a deployment, so:
/// * the successful body is cached in memory for [maxAge];
/// * the `ETag` is sent back as `If-None-Match`, and a `304` reuses the cached
///   body — the deployment pays for two bytes when nothing changed.
///
/// The cache is per process on purpose: this client owns no storage, so a fresh
/// launch always revalidates. A disk cache arrives with `data_cache`, which is
/// where every other persisted byte lives.
final class SystemConfigClient {
  SystemConfigClient({
    required this.dio,
    this.maxAge = const Duration(hours: 12),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// The `/v1` client this reads through; its `baseUrl` must be the origin.
  final Dio dio;

  /// How long a cached configuration is trusted before it is revalidated.
  final Duration maxAge;

  final DateTime Function() _clock;

  SystemConfig? _cached;
  String? _etag;
  DateTime? _validatedAt;

  /// The configuration for this session.
  ///
  /// Concurrent callers share one request: the second caller awaits the first
  /// one instead of starting a duplicate.
  Future<SystemConfig>? _inFlight;

  Future<SystemConfig> load({bool forceRefresh = false}) {
    final cached = _cached;
    if (!forceRefresh && cached != null && !_isStale()) return Future.value(cached);
    return _inFlight ??= _fetch().whenComplete(() => _inFlight = null);
  }

  /// Forgets the body and its validator; the next [load] revalidates cold.
  void clearCache() {
    _cached = null;
    _etag = null;
    _validatedAt = null;
  }

  bool _isStale() {
    final validatedAt = _validatedAt;
    if (validatedAt == null) return true;
    return _clock().difference(validatedAt) >= maxAge;
  }

  Future<SystemConfig> _fetch() async {
    final etag = _etag;
    final Response<Map<String, Object?>> response;
    try {
      response = await dio.get<Map<String, Object?>>(
        '/v1/config',
        options: Options(
          headers: {'If-None-Match': ?etag},
          // The route is public: a fresh install has no session yet, and asking
          // the session for a token would reject the request before it left.
          extra: <String, Object?>{AuthHeaderInterceptor.skipKey: true},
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
    _etag = response.headers.value('etag');
    _validatedAt = _clock();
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
