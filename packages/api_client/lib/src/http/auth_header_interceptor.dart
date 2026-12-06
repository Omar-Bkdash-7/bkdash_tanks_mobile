import 'package:dio/dio.dart';

/// Supplies the access token a request should carry, or null while signed out.
///
/// It is asynchronous because the session refreshes a token that is inside its
/// expiry window before the request leaves (design/04). The session owns the
/// single-flight refresh; this stack only asks for the current token.
typedef AccessTokenProvider = Future<String?> Function();

/// Adds `Authorization: Bearer <access>` to every request that has a token.
///
/// A caller that set its own `Authorization` header keeps it: the two places
/// that need one (a refresh call that must *not* send the expired access token,
/// and a test) would otherwise be silently overwritten.
final class AuthHeaderInterceptor extends Interceptor {
  AuthHeaderInterceptor({
    required this.accessToken,
    this.header = defaultHeader,
    this.scheme = 'Bearer',
  });

  static const String defaultHeader = 'Authorization';

  /// Where a caller marks a request that must not carry the session token.
  ///
  /// `POST /v1/auth/refresh` and the OTP/register routes authenticate with the
  /// body they send, not with the access token of the session they may replace.
  static const String skipKey = 'skipAuthHeader';

  /// Where the interceptor records that it added the header.
  ///
  /// A 401 refresh may only replace a token this interceptor added; a caller
  /// that set its own `Authorization` keeps it, exactly as in [onRequest].
  static const String addedKey = 'authHeaderAdded';

  /// Where the session's current access token comes from.
  final AccessTokenProvider accessToken;

  /// The header name.
  final String header;

  /// The authentication scheme; the contract uses `Bearer`.
  final String scheme;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra[skipKey] == true || _hasHeader(options.headers, header)) {
      handler.next(options);
      return;
    }

    final String? token;
    try {
      token = await accessToken();
    } catch (error, stackTrace) {
      // A session that cannot produce a token is not an HTTP failure; let the
      // caller see why the request never left.
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          type: DioExceptionType.unknown,
        ),
      );
      return;
    }

    if (token != null && token.isNotEmpty) {
      options.headers[header] = '$scheme $token';
      options.extra[addedKey] = true;
    }
    handler.next(options);
  }

  static bool _hasHeader(Map<String, dynamic> headers, String name) {
    for (final key in headers.keys) {
      if (key.toLowerCase() == name.toLowerCase()) return true;
    }
    return false;
  }
}
