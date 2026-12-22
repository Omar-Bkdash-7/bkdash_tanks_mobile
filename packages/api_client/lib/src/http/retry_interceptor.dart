import 'dart:math';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import 'idempotency_interceptor.dart';
import 'retry_after.dart';

/// Retries a request that is safe to replay.
///
/// Rules (design/03, task P2.2):
/// * `GET` and `HEAD` retry on a network failure and on `429` / `5xx`, with
///   exponential backoff plus jitter; a `Retry-After` header wins over the
///   backoff, because the server knows when its window closes.
/// * `POST` retries **only** on a network failure, and only when it carries an
///   idempotency key — that is the one case where the gateway can recognise a
///   replay. A `409 request_in_progress` is *not* retried: the first attempt is
///   still running.
/// * Everything else is handed to the error mapper immediately.
///
/// Attempts are counted on [RequestOptions.extra] of the same request object,
/// so the correlation id and the idempotency key of the logical request survive
/// every attempt.
final class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxAttempts = 3,
    this.baseDelay = const Duration(milliseconds: 300),
    this.maxDelay = const Duration(seconds: 8),
    Random? random,
    Future<void> Function(Duration)? sleep,
    DateTime Function()? clock,
  }) : _random = random ?? Random(),
       _sleep = sleep ?? Future<void>.delayed,
       _clock = clock ?? DateTime.now {
    if (maxAttempts < 1) {
      throw ArgumentError.value(maxAttempts, 'maxAttempts', 'must be at least 1');
    }
  }

  /// Where the attempt counter lives on [RequestOptions.extra].
  static const String attemptsKey = 'retryAttempts';

  /// Where a caller marks a request that must not be retried.
  ///
  /// The bootstrap config read uses it so one short timeout bounds startup;
  /// retrying a black-holed network would multiply that wait before the
  /// startup error screen can offer an explicit retry.
  static const String skipKey = 'skipRetry';

  /// The client the retry is sent through.
  final Dio dio;

  /// Total attempts, including the first one. `1` disables retrying.
  final int maxAttempts;

  /// The first backoff step; each further step doubles it.
  final Duration baseDelay;

  /// The backoff ceiling.
  final Duration maxDelay;

  final Random _random;
  final Future<void> Function(Duration) _sleep;
  final DateTime Function() _clock;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final RequestOptions options = err.requestOptions;
    final int attempted = options.extra[attemptsKey] as int? ?? 0;

    if (!_shouldRetry(err, attempted) || options.cancelToken?.isCancelled == true) {
      handler.next(err);
      return;
    }

    options.extra[attemptsKey] = attempted + 1;
    await _sleep(_delayFor(err, attempted + 1));

    try {
      final Response<dynamic> response = await dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on AppFailure catch (failure, stackTrace) {
      // Fetching through [BkdashDio] turns a mapped failure back into an app
      // failure; the chain expects a DioException to continue.
      handler.next(
        DioException(
          requestOptions: options,
          response: err.response,
          type: DioExceptionType.unknown,
          error: failure,
          stackTrace: stackTrace,
        ),
      );
    } on DioException catch (next) {
      handler.next(next);
    }
  }

  bool _shouldRetry(DioException error, int attempted) {
    if (error.requestOptions.extra[skipKey] == true) return false;
    if (attempted + 1 >= maxAttempts) return false;

    final String method = error.requestOptions.method.toUpperCase();
    final int? status = error.response?.statusCode;
    final bool retryableStatus =
        status == 429 || status == 500 || status == 502 || status == 503 || status == 504;

    if (method == 'GET' || method == 'HEAD') {
      return _isNetworkFailure(error) || retryableStatus;
    }
    if (method == 'POST') {
      final bool hasKey = error.requestOptions.extra[Idempotency.extraKey] is String;
      return _isNetworkFailure(error) && hasKey;
    }
    return false;
  }

  /// The wait before attempt number [attempt] (2 means the second attempt).
  Duration _delayFor(DioException error, int attempt) {
    final Duration? fromServer = parseRetryAfter(
      error.response?.headers.value('retry-after'),
      clock: _clock,
    );
    if (fromServer != null) return fromServer;

    return _backoff(attempt);
  }

  /// Exponential backoff with equal jitter: half the step is fixed, half is
  /// spread over [`0`, step] so a fleet of clients does not wake together.
  Duration _backoff(int attempt) {
    final int step = baseDelay.inMilliseconds * (1 << (attempt - 1));
    final int capped = step > maxDelay.inMilliseconds ? maxDelay.inMilliseconds : step;
    final int half = capped ~/ 2;
    return Duration(milliseconds: half + _random.nextInt(half + 1));
  }

  static bool _isNetworkFailure(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.unknown => error.error is! FormatException,
      _ => false,
    };
  }
}
