import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import 'correlation_id_interceptor.dart';

/// Writes one redacted line per request: method, path, status, duration and the
/// correlation id — and nothing else.
///
/// Bodies and headers are deliberately never logged: an OTP request body and an
/// `Authorization` header are exactly what must not reach a sink. The path is
/// logged without its query, which can carry a search term or an e-mail. The
/// logger passed by [BkdashHttp] is wrapped in [RedactingLogger] as a second
/// line of defence.
final class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this.logger, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  /// Where the start instant lives on [RequestOptions.extra].
  static const String startedAtKey = 'requestStartedAt';

  final BkdashLogger logger;
  final DateTime Function() _clock;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[startedAtKey] = _clock();
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final String path = response.requestOptions.uri.path;
    logger.log(
      LogLevel.debug,
      '${response.requestOptions.method} $path → ${response.statusCode}',
      fields: _fields(response.requestOptions, status: response.statusCode),
      correlationId: _correlationId(response.requestOptions),
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final Object? cause = err.error;
    final String code = cause is AppFailure ? cause.code : 'transport';
    final String path = err.requestOptions.uri.path;
    final bool serverSide = cause is ServerFailure || cause is UnknownFailure;
    logger.log(
      serverSide ? LogLevel.error : LogLevel.warning,
      '${err.requestOptions.method} $path failed ($code)',
      fields: _fields(err.requestOptions, status: err.response?.statusCode),
      // The failure knows the server's own support code; the request's id is
      // only what the app sent, and a gateway may answer with another one.
      correlationId:
          (cause is AppFailure ? cause.correlationId : null) ?? _correlationId(err.requestOptions),
    );
    handler.next(err);
  }

  Map<String, Object?> _fields(RequestOptions options, {int? status}) {
    final Object? startedAt = options.extra[startedAtKey];
    final int? elapsedMs = startedAt is DateTime
        ? _clock().difference(startedAt).inMilliseconds
        : null;
    return <String, Object?>{
      'method': options.method,
      'path': options.uri.path,
      'status': ?status,
      'durationMs': ?elapsedMs,
    };
  }

  static String? _correlationId(RequestOptions options) {
    final Object? value = options.extra[CorrelationIdInterceptor.extraKey];
    return value is String ? value : null;
  }
}
