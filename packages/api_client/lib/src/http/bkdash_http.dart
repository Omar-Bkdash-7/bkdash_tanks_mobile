import 'dart:math';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../generated/bkdash_api.dart';
import 'auth_header_interceptor.dart';
import 'bkdash_dio.dart';
import 'correlation_id_interceptor.dart';
import 'error_mapper_interceptor.dart';
import 'idempotency_interceptor.dart';
import 'logging_interceptor.dart';
import 'rate_deviation.dart';
import 'refresh_on_unauthorized_interceptor.dart';
import 'request_timing_interceptor.dart';
import 'retry_interceptor.dart';

/// The `/v1` transport of design/02: one Dio, one ordered interceptor stack and
/// the generated facade on top of it.
///
/// ```dart
/// final http = BkdashHttp(
///   baseUrl: config.apiBaseUrl,
///   accessToken: () => session.accessToken(),
///   logger: logger,
/// );
/// final me = await http.api.me.meControllerGet();
/// ```
///
/// The order is the contract of this class and of task P2.2:
/// correlation id → auth header → idempotency → retry → 401 refresh → error
/// mapper → logging, with the rate-deviation observer appended (it only reads
/// responses). A later interceptor sees what the earlier ones decided: the
/// retry reuses the id and key, the 401 refresh replays once with the rotated
/// token, the error mapper names the failure, and the logger only ever sees the
/// mapped outcome.
final class BkdashHttp {
  BkdashHttp._(this.dio, this._rateDeviation, this.timings);

  /// Builds the stack.
  ///
  /// [baseUrl] is the origin (`https://api.example`), not the `/v1` prefix: the
  /// generated paths already carry it, and Dio would drop a base path anyway
  /// for an absolute path.
  ///
  /// [accessToken] supplies the session's token; [onUnauthorized] is the
  /// session's single-flight refresh. When both are given, a 401 on a request
  /// that carried the session token refreshes once and replays the request
  /// (design/04); without [onUnauthorized] the 401 is mapped like any other.
  ///
  /// [adapter] is for tests; production leaves it null so the platform adapter
  /// is used. [idleTimeout] and [maxConnectionsPerHost] tune that adapter's
  /// native socket pool; they are ignored when a test [adapter] is supplied.
  factory BkdashHttp({
    required Uri baseUrl,
    required BkdashLogger logger,
    AccessTokenProvider? accessToken,
    Future<bool> Function()? onUnauthorized,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 30),
    Duration sendTimeout = const Duration(seconds: 30),
    Duration idleTimeout = BkdashDio.defaultIdleTimeout,
    int? maxConnectionsPerHost = BkdashDio.defaultMaxConnectionsPerHost,
    int maxAttempts = 3,
    Duration retryBaseDelay = const Duration(milliseconds: 300),
    Duration retryMaxDelay = const Duration(seconds: 8),
    bool requireIdempotencyKey = true,
    IdGenerator? correlationIds,
    Random? random,
    Future<void> Function(Duration)? sleep,
    DateTime Function()? clock,
    HttpClientAdapter? adapter,
    RequestTimingMetrics? timingMetrics,
    int timingLogEvery = 25,
  }) {
    if (!baseUrl.hasScheme || baseUrl.host.isEmpty) {
      throw ArgumentError.value(baseUrl, 'baseUrl', 'must be an absolute URL');
    }
    if (baseUrl.scheme != 'http' && baseUrl.scheme != 'https') {
      throw ArgumentError.value(baseUrl, 'baseUrl', 'must be http or https');
    }

    final BkdashDio dio = BkdashDio(
      adapter: adapter,
      idleTimeout: idleTimeout,
      maxConnectionsPerHost: maxConnectionsPerHost,
      options: BaseOptions(
        baseUrl: baseUrl.toString(),
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: sendTimeout,
        // The contract is JSON and UTF-8; asking for gzip keeps a list answer
        // small on a mobile connection (dart:io decompresses transparently).
        headers: <String, Object?>{
          Headers.acceptHeader: Headers.jsonContentType,
          'accept-encoding': 'gzip',
        },
      ),
    );

    final RateDeviationInterceptor rateDeviation = RateDeviationInterceptor();
    final RequestTimingMetrics timings = timingMetrics ?? RequestTimingMetrics();

    dio.interceptors.addAll(<Interceptor>[
      CorrelationIdInterceptor(ids: correlationIds),
      if (accessToken != null) AuthHeaderInterceptor(accessToken: accessToken),
      IdempotencyInterceptor(requireForUnsafeMethods: requireIdempotencyKey),
      RetryInterceptor(
        dio: dio,
        maxAttempts: maxAttempts,
        baseDelay: retryBaseDelay,
        maxDelay: retryMaxDelay,
        random: random,
        sleep: sleep,
        clock: clock,
      ),
      if (onUnauthorized != null)
        RefreshOnUnauthorizedInterceptor(dio: dio, refresh: onUnauthorized),
      ErrorMapperInterceptor(),
      // Redaction is part of the logging path, so no sink can leak a token even
      // if a future interceptor passes one in a message.
      LoggingInterceptor(RedactingLogger(inner: logger), clock: clock),
      RequestTimingInterceptor(
        timings,
        logger: RedactingLogger(inner: logger),
        clock: clock,
        logEvery: timingLogEvery,
      ),
      rateDeviation,
    ]);

    return BkdashHttp._(dio, rateDeviation, timings);
  }

  /// The transport every generated client shares.
  final BkdashDio dio;

  /// Per-endpoint latency collected over this client's lifetime, exposed to
  /// the diagnostics report (audit 2.9).
  final RequestTimingMetrics timings;

  final RateDeviationInterceptor _rateDeviation;
  BkdashApi? _api;

  /// The generated `/v1` facade, grouped by contract tag.
  BkdashApi get api => _api ??= BkdashApi(dio);

  /// `X-Rate-Deviation-Warning` events, one per response that carried one.
  Stream<RateDeviationWarning> get rateDeviationWarnings => _rateDeviation.warnings;

  /// Closes the warning stream and the socket pool. A disposed client cannot be
  /// reused; the app builds another one per session.
  Future<void> dispose() async {
    await _rateDeviation.close();
    dio.close(force: true);
  }
}
