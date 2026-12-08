import 'dart:convert';
import 'dart:io';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import 'correlation_id_interceptor.dart';
import 'retry_after.dart';

/// The failure body of the contract: `{ code, message, details?, correlationId }`.
///
/// It is parsed defensively — a proxy or a gateway bug can answer HTML — and a
/// body that is not the envelope leaves the fields null, so the mapper falls
/// back to the status code.
final class HttpErrorEnvelope {
  const HttpErrorEnvelope({
    required this.code,
    required this.message,
    this.correlationId,
    this.details,
    this.attemptsLeft,
  });

  /// Reads the envelope from Dio's decoded body, or returns null.
  static HttpErrorEnvelope? tryParse(Object? body) {
    final Object? decoded = body is String ? _tryDecodeJson(body) : body;
    if (decoded is! Map) return null;

    final Object? code = decoded['code'];
    if (code is! String || code.isEmpty) return null;
    final Object? message = decoded['message'];
    final Object? correlationId = decoded['correlationId'];
    final Object? details = decoded['details'];
    final Object? attemptsLeft = decoded['attemptsLeft'];
    return HttpErrorEnvelope(
      code: code,
      message: message is String ? message : code,
      correlationId: correlationId is String && correlationId.isNotEmpty ? correlationId : null,
      details: details is Map ? details.cast<String, Object?>() : null,
      attemptsLeft: attemptsLeft is int && attemptsLeft >= 0 ? attemptsLeft : null,
    );
  }

  static Object? _tryDecodeJson(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  /// The stable business reason; branch on this, never on [message].
  final String code;

  /// English text for logs and support (design/03).
  final String message;

  /// The server's support code for this response.
  final String? correlationId;

  /// Code-specific payload; a validation failure carries `issues`.
  final Map<String, Object?>? details;

  /// The attempts left on a counted credential refusal (OTP verify).
  final int? attemptsLeft;
}

/// Turns every transport outcome into the app's failure vocabulary.
///
/// It runs *before* the logging interceptor (and after retry), so the log line
/// names a failure the UI understands and the retry policy never sees an
/// [AppFailure]. The failure is stored on [DioException.error]; [BkdashDio]
/// unwraps it before a caller sees it.
final class ErrorMapperInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final Object? cause = err.error;
    if (cause is AppFailure || cause is ArgumentError) {
      // Already mapped, or a caller bug the app must not disguise.
      handler.next(err);
      return;
    }

    final AppFailure failure = map(err);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: failure,
        stackTrace: err.stackTrace,
        message: failure.message,
      ),
    );
  }

  /// The failure [error] represents.
  static AppFailure map(DioException error) {
    final Object? cause = error.error;
    if (cause is AppFailure) {
      // The token provider already speaks the app's vocabulary (a local error).
      return cause;
    }

    final Response<dynamic>? response = error.response;
    final HttpErrorEnvelope? envelope = HttpErrorEnvelope.tryParse(response?.data);
    final String? correlationId = _correlationId(error, envelope);

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => TimeoutFailure(
        correlationId: correlationId,
        message: error.message ?? 'the request timed out',
      ),
      DioExceptionType.connectionError => NetworkFailure(
        correlationId: correlationId,
        message: error.message ?? 'the request did not reach the server',
      ),
      DioExceptionType.badCertificate => NetworkFailure(
        correlationId: correlationId,
        message: 'the server certificate was refused',
      ),
      DioExceptionType.cancel => UnknownFailure(
        correlationId: correlationId,
        message: 'the request was cancelled',
        cause: error,
      ),
      DioExceptionType.badResponse => _fromStatus(
        error,
        envelope,
        correlationId,
        response?.statusCode,
      ),
      DioExceptionType.unknown => _fromUnknown(error, envelope, correlationId),
    };
  }

  static AppFailure _fromStatus(
    DioException error,
    HttpErrorEnvelope? envelope,
    String? correlationId,
    int? status,
  ) {
    final String? message = envelope?.message ?? error.message;

    if (status == 401) {
      return UnauthorizedFailure(
        attemptsLeft: envelope?.attemptsLeft,
        correlationId: correlationId,
        message: message,
      );
    }
    if (status == 403) {
      return ForbiddenFailure(
        permission: _permission(envelope),
        correlationId: correlationId,
        message: message,
      );
    }
    if (status == 404) {
      return NotFoundFailure(correlationId: correlationId, message: message);
    }

    final String? code = envelope?.code;
    if (status == 409) {
      if (code == 'version_conflict') {
        return ConflictFailure(
          ConflictReason.versionConflict,
          correlationId: correlationId,
          message: message,
        );
      }
      if (code == 'request_in_progress') {
        return ConflictFailure(
          ConflictReason.inProgress,
          correlationId: correlationId,
          message: message,
        );
      }
      return _businessOrUnknown(code, correlationId, message);
    }

    if (status == 429) {
      return RateLimitedFailure(
        retryAfter:
            parseRetryAfter(error.response?.headers.value('retry-after')) ??
            const Duration(seconds: 1),
        businessCode: code,
        correlationId: correlationId,
        message: message,
      );
    }

    if (status != null && status >= 500) {
      return ServerFailure(correlationId: correlationId, message: message);
    }

    if (status == 400 || status == 422) {
      final ValidationFailure? validation = _validation(envelope, correlationId, message);
      if (validation != null) return validation;
      return _businessOrUnknown(code, correlationId, message);
    }

    return _businessOrUnknown(code, correlationId, message);
  }

  static AppFailure _fromUnknown(
    DioException error,
    HttpErrorEnvelope? envelope,
    String? correlationId,
  ) {
    final Object? cause = error.error;
    if (cause is SocketException || cause is HttpException) {
      return NetworkFailure(
        correlationId: correlationId,
        message: error.message ?? 'the connection failed',
      );
    }
    if (cause is FormatException) {
      return UnknownFailure(
        correlationId: correlationId,
        message: 'the response body is not valid JSON',
        cause: cause,
      );
    }
    return UnknownFailure(
      correlationId: correlationId,
      message: error.message ?? error.toString(),
      cause: cause,
    );
  }

  /// A validation refusal: `details.issues` is a list of `{path, code, message}`.
  static ValidationFailure? _validation(
    HttpErrorEnvelope? envelope,
    String? correlationId,
    String? message,
  ) {
    if (envelope == null) return null;
    final Map<String, List<String>> fields = <String, List<String>>{};
    final Object? issues = envelope.details?['issues'];
    if (issues is List) {
      for (final Object? issue in issues) {
        if (issue is! Map) continue;
        final Object? path = issue['path'];
        final Object? text = issue['message'];
        if (path is! String || path.isEmpty || text is! String || text.isEmpty) continue;
        (fields[path] ??= <String>[]).add(text);
      }
    }
    if (fields.isEmpty && envelope.code != 'body_validation') return null;
    return ValidationFailure(
      fields,
      correlationId: correlationId,
      message: message ?? envelope.message,
    );
  }

  static AppFailure _businessOrUnknown(String? code, String? correlationId, String? message) {
    if (code == null) {
      return UnknownFailure(correlationId: correlationId, message: message);
    }
    return BusinessFailure(code, correlationId: correlationId, message: message);
  }

  static Permission? _permission(HttpErrorEnvelope? envelope) {
    final Object? value = envelope?.details?['permission'];
    return value is String ? Permission.tryParse(value) : null;
  }

  static String? _correlationId(DioException error, HttpErrorEnvelope? envelope) {
    final Object? fromRequest = error.requestOptions.extra[CorrelationIdInterceptor.extraKey];
    return envelope?.correlationId ??
        error.response?.headers.value(CorrelationIdInterceptor.defaultHeader) ??
        (fromRequest is String ? fromRequest : null);
  }
}
