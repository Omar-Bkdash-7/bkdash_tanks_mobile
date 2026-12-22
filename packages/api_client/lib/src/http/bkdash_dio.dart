import 'dart:io';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

/// A [Dio] that surfaces the HTTP stack's failures as [AppFailure]s.
///
/// Every refusal is mapped to the app's vocabulary by
/// `ErrorMapperInterceptor`, which can only store the failure on a
/// [DioException] (that is the type Dio's interceptor API accepts). This
/// subclass unwraps it, so a repository or a generated client awaits a normal
/// call and catches `NetworkFailure`, `NotFoundFailure`, … — never a
/// transport-specific exception.
///
/// A caller mistake (a missing or short idempotency key) is *not* an
/// [AppFailure]: it is a bug in the app, and it is rethrown as the
/// [ArgumentError] the interceptor raised.
final class BkdashDio extends DioMixin implements Dio {
  BkdashDio({
    required BaseOptions options,
    HttpClientAdapter? adapter,
    Duration idleTimeout = defaultIdleTimeout,
    int? maxConnectionsPerHost = defaultMaxConnectionsPerHost,
  }) {
    if (idleTimeout <= Duration.zero) {
      throw ArgumentError.value(idleTimeout, 'idleTimeout', 'must be greater than zero');
    }
    if (maxConnectionsPerHost != null && maxConnectionsPerHost < 1) {
      throw ArgumentError.value(
        maxConnectionsPerHost,
        'maxConnectionsPerHost',
        'must be at least 1',
      );
    }
    this.options = options;
    httpClientAdapter =
        adapter ??
        IOHttpClientAdapter(
          createHttpClient: () {
            final HttpClient client = HttpClient();
            client.idleTimeout = idleTimeout;
            client.maxConnectionsPerHost = maxConnectionsPerHost;
            return client;
          },
        );
  }

  /// How long an idle connection stays in the pool before it is closed.
  ///
  /// Dio's own adapter replaces Dart's 15 s default with 3 s. On a mobile
  /// network the next screen usually arrives after that, so keeping the
  /// connection warm for 15 s avoids a fresh DNS + TLS handshake on every
  /// screen without holding sockets open indefinitely.
  static const Duration defaultIdleTimeout = Duration(seconds: 15);

  /// The cap on concurrent connections to one host.
  ///
  /// Six follows the browser convention: enough parallel reads for one screen,
  /// while bounding socket use on a mobile connection instead of letting a
  /// burst of requests open an arbitrary number of connections.
  static const int defaultMaxConnectionsPerHost = 6;

  @override
  Future<Response<T>> fetch<T>(RequestOptions requestOptions) async {
    try {
      return await super.fetch<T>(requestOptions);
    } on DioException catch (error, stackTrace) {
      final cause = error.error;
      if (cause is AppFailure || cause is ArgumentError) {
        Error.throwWithStackTrace(cause as Object, stackTrace);
      }
      rethrow;
    }
  }
}
