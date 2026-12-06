import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers requests from code and keeps them.
///
/// It is local to `auth` because `bkdash_testing` depends on this package; a
/// dev-dependency back would be a cycle in the workspace's one pub graph.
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
Map<String, Object?> errorEnvelope(
  String code, {
  String message = 'Refused',
  String? correlationId = 'support-code-1',
}) => <String, Object?>{'code': code, 'message': message, 'correlationId': ?correlationId};

/// The pair body `/auth/otp/verify` and `/auth/refresh` return.
Map<String, Object?> pairJson({
  required String accessToken,
  required String refreshToken,
  int expiresInSeconds = 900,
}) => <String, Object?>{
  'accessToken': accessToken,
  'refreshToken': refreshToken,
  'tokenType': 'Bearer',
  'expiresInSeconds': expiresInSeconds,
};
