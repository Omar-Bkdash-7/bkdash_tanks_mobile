import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockDioAdapter', () {
    test('records the request and answers JSON', () async {
      final adapter = MockDioAdapter.json(
        {'ok': true},
        statusCode: 201,
        headers: {
          'x-request': ['one'],
        },
      );
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example'))..httpClientAdapter = adapter;

      final response = await dio.get<Map<String, Object?>>(
        '/v1/config',
        queryParameters: {'currency': 'USD'},
      );

      expect(response.statusCode, 201);
      expect(response.data, {'ok': true});
      expect(response.headers.value('x-request'), 'one');
      expect(response.headers.value(Headers.contentTypeHeader), contains('application/json'));

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/v1/config');
      expect(request.queryParameters, {'currency': 'USD'});
      expect(request.uri.toString(), 'https://api.example/v1/config?currency=USD');
    });

    test('a handler can answer each request differently, and the body is recorded', () async {
      final adapter = MockDioAdapter((request) {
        return jsonResponse({
          'path': request.path,
        }, statusCode: request.path == '/missing' ? 404 : 200);
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example', validateStatus: (_) => true))
        ..httpClientAdapter = adapter;

      final created = await dio.post<Map<String, Object?>>('/orders', data: {'id': 'o-1'});
      final missing = await dio.get<Map<String, Object?>>('/missing');

      expect(created.data, {'path': '/orders'});
      expect(missing.statusCode, 404);
      expect(missing.data, {'path': '/missing'});
      expect(adapter.requests.first.method, 'POST');
      expect(adapter.requests.first.data, {'id': 'o-1'});
      expect(adapter.requests.last.method, 'GET');
    });

    test('Dio still maps a non-2xx answer to a DioException', () async {
      final adapter = MockDioAdapter.json({'code': 'not_found'}, statusCode: 404);
      final dio = Dio()..httpClientAdapter = adapter;

      await expectLater(
        dio.get<Map<String, Object?>>('https://api.example/missing'),
        throwsA(
          isA<DioException>().having((error) => error.response?.statusCode, 'statusCode', 404),
        ),
      );
    });

    test('clearRequests leaves the adapter usable and keeps old snapshots', () async {
      final adapter = MockDioAdapter.json({'ok': true});
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example'))..httpClientAdapter = adapter;

      await dio.get<Map<String, Object?>>('/one');
      final snapshot = adapter.requests;

      adapter.clearRequests();
      expect(adapter.requests, isEmpty);
      expect(snapshot, hasLength(1));

      await dio.get<Map<String, Object?>>('/two');
      expect(adapter.requests.single.path, '/two');
    });

    test('close is a no-op, so tearDown can call it twice', () {
      final adapter = MockDioAdapter.json(const <String, Object?>{});

      adapter.close();
      adapter.close(force: true);
    });
  });
}
