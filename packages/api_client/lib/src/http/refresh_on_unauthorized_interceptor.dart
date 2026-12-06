import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import 'auth_header_interceptor.dart';

/// Refreshes the session once and retries the request that got a `401`.
///
/// Design/04: every concurrent 401 awaits one shared refresh, the rotated pair
/// is persisted before waiters are released, and the original request is
/// retried **once** — never in a loop. The refresh itself belongs to the
/// session controller; this interceptor only asks for it through [refresh] and
/// replays the same [RequestOptions], so the correlation id, the idempotency
/// key and the retry counter of the logical request survive.
///
/// It only acts on a token [AuthHeaderInterceptor] added. A caller-supplied
/// `Authorization` (a refresh call, a test) is left alone, and the auth routes
/// themselves are skipped: their `401` is the answer ("wrong code", "rotated
/// token"), not an expired session.
final class RefreshOnUnauthorizedInterceptor extends Interceptor {
  RefreshOnUnauthorizedInterceptor({required this.dio, required this.refresh});

  /// Where the interceptor records that it has already replayed this request.
  static const String retriedKey = 'authRetried';

  /// The client the replay is sent through.
  final Dio dio;

  /// Asks the session for a fresh token; `false` means the session ended.
  final Future<bool> Function() refresh;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final RequestOptions options = err.requestOptions;
    if (!_shouldRefresh(err, options)) {
      handler.next(err);
      return;
    }

    final bool refreshed;
    try {
      refreshed = await refresh();
    } on Object {
      // The session controller has already published why (offline, revoked,
      // refused); the original 401 is what the caller should see.
      handler.next(err);
      return;
    }
    if (!refreshed) {
      handler.next(err);
      return;
    }

    options.extra[retriedKey] = true;
    options.headers.remove(AuthHeaderInterceptor.defaultHeader);
    options.extra.remove(AuthHeaderInterceptor.addedKey);

    try {
      final Response<dynamic> response = await dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on AppFailure catch (failure, stackTrace) {
      // `BkdashDio` unwraps the mapped failure; the chain expects a
      // `DioException` to carry it on to the next error interceptor.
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

  bool _shouldRefresh(DioException err, RequestOptions options) {
    if (err.response?.statusCode != 401) return false;
    if (options.extra[retriedKey] == true) return false;
    if (options.extra[AuthHeaderInterceptor.addedKey] != true) return false;
    return !_isAuthEndpoint(options.path);
  }

  /// The auth routes answer 401 for their own reasons; only `me` is a session
  /// request. Keeping this in one place means a new auth route is exempt by
  /// default, which is the safe direction.
  static bool _isAuthEndpoint(String path) {
    final String normalized = path.endsWith('/') && path.length > 1
        ? path.substring(0, path.length - 1)
        : path;
    return normalized.startsWith('/v1/auth/') && normalized != '/v1/auth/me';
  }
}
