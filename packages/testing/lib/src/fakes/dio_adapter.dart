import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// The callback a [MockDioAdapter] uses to answer one request.
///
/// Return a [ResponseBody] directly when the answer is fixed, or await work
/// first when a test needs to prove that a request reached the network layer.
typedef DioResponder = FutureOr<ResponseBody> Function(RequestOptions request);

/// A Dio [HttpClientAdapter] that answers from code and records every request.
///
/// It replaces the socket, not Dio: interceptors, `validateStatus`, decoding
/// and `DioException` mapping still run, so a repository test exercises the
/// same path production does.
///
/// ```dart
/// final adapter = MockDioAdapter.json({'ok': true});
/// final dio = Dio(BaseOptions(baseUrl: 'https://api.example'))
///   ..httpClientAdapter = adapter;
///
/// await repository.load();
///
/// expect(adapter.requests.single.path, '/v1/config');
/// ```
final class MockDioAdapter implements HttpClientAdapter {
  MockDioAdapter(this._responder);

  /// Answers every request with [body] encoded as JSON.
  ///
  /// [headers] are added to the response; the JSON content type is always set.
  factory MockDioAdapter.json(
    Object? body, {
    int statusCode = 200,
    Map<String, List<String>>? headers,
  }) {
    return MockDioAdapter((_) => jsonResponse(body, statusCode: statusCode, headers: headers));
  }

  final DioResponder _responder;
  final List<RequestOptions> _requests = <RequestOptions>[];

  /// The requests this adapter has answered, oldest first.
  ///
  /// The list is a copy: clearing the adapter does not mutate a list a test is
  /// still holding.
  List<RequestOptions> get requests => List<RequestOptions>.unmodifiable(_requests);

  /// Removes the record, so one adapter can serve two phases of a test.
  void clearRequests() => _requests.clear();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    _requests.add(options);
    return _responder(options);
  }

  @override
  void close({bool force = false}) {}
}

/// A JSON [ResponseBody] with the headers Dio expects.
///
/// Use it inside a [MockDioAdapter] handler when the status or headers depend
/// on the request.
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
