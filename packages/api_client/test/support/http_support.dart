import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

/// Answers requests from code and keeps them, like the testing kit's adapter.
///
/// It is local to `api_client` because `bkdash_testing` depends on this package;
/// a dev-dependency back would be a cycle, and pub resolves a workspace as one
/// graph even for dev dependencies.
final class RecordingAdapter implements HttpClientAdapter {
  RecordingAdapter(this.responder);

  final FutureOr<ResponseBody> Function(RequestOptions request) responder;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return responder(options);
  }

  @override
  void close({bool force = false}) {}
}

/// A JSON response with the headers Dio expects.
ResponseBody jsonResponse(
  Object? body, {
  int statusCode = 200,
  Map<String, List<String>>? headers,
}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      ...?headers,
    },
  );
}

/// The contract's failure body.
Map<String, Object?> envelope(
  String code, {
  String message = 'Refused',
  String correlationId = 'support-code-1',
  Map<String, Object?>? details,
}) => <String, Object?>{
  'code': code,
  'message': message,
  'correlationId': correlationId,
  'details': ?details,
};

/// Keeps every record so a test can assert what a sink was told.
final class MemoryLogger implements BkdashLogger {
  final List<
    ({LogLevel level, String message, Map<String, Object?>? fields, String? correlationId})
  >
  records = [];

  @override
  void log(
    LogLevel level,
    String message, {
    Map<String, Object?>? fields,
    Object? error,
    StackTrace? stackTrace,
    String? correlationId,
  }) {
    records.add((level: level, message: message, fields: fields, correlationId: correlationId));
  }
}

/// The defaults a test rarely cares about, with every knob exposed.
({BkdashHttp http, RecordingAdapter adapter, MemoryLogger logger, List<Duration> sleeps})
buildHttp({
  FutureOr<ResponseBody> Function(RequestOptions request)? responder,
  String? token,
  AccessTokenProvider? accessToken,
  Future<bool> Function()? onUnauthorized,
  int maxAttempts = 1,
  bool requireIdempotencyKey = true,
}) {
  final adapter = RecordingAdapter(
    responder ?? (RequestOptions request) => jsonResponse(<String, Object?>{'ok': true}),
  );
  final logger = MemoryLogger();
  final sleeps = <Duration>[];
  final http = BkdashHttp(
    baseUrl: Uri.parse('https://api.example'),
    logger: logger,
    accessToken: accessToken ?? (token == null ? null : () async => token),
    onUnauthorized: onUnauthorized,
    maxAttempts: maxAttempts,
    requireIdempotencyKey: requireIdempotencyKey,
    correlationIds: FixedIdGenerator(<String>['00000000-0000-4000-8000-000000000001']),
    adapter: adapter,
    sleep: (Duration delay) async => sleeps.add(delay),
  );
  return (http: http, adapter: adapter, logger: logger, sleeps: sleeps);
}
