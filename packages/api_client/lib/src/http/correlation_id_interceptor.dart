import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

/// Gives every request a correlation id and keeps it for the whole retry.
///
/// The gateway echoes `x-correlation-id` and puts it in every error body, and
/// the support code the user reads back is that value (design/03). One id is
/// chosen before the request leaves the app — retries reuse it, so a support
/// ticket covers every attempt of the same intent.
///
/// The value also lives in [RequestOptions.extra] under [extraKey], so the
/// error mapper and the logger can attach it to a failure without parsing
/// headers.
final class CorrelationIdInterceptor extends Interceptor {
  CorrelationIdInterceptor({IdGenerator? ids, this.header = defaultHeader})
    : _ids = ids ?? UuidV4Generator();

  /// The header the contract documents and the gateway echoes.
  static const String defaultHeader = 'x-correlation-id';

  /// Where the id is kept on [RequestOptions.extra].
  static const String extraKey = 'correlationId';

  final IdGenerator _ids;

  /// The header name, lowercase as Dio stores response headers.
  final String header;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final Object? existing = _headerValue(options.headers, header) ?? options.extra[extraKey];
    final String correlationId = existing is String && existing.trim().isNotEmpty
        ? existing.trim()
        : _ids.newId();
    options.headers[header] = correlationId;
    options.extra[extraKey] = correlationId;
    handler.next(options);
  }

  /// Reads [name] from a header map without caring how the caller cased it.
  static Object? _headerValue(Map<String, dynamic> headers, String name) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == name) return entry.value;
    }
    return null;
  }
}
