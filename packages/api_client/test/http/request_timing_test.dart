import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/http_support.dart';

void main() {
  group('path normalisation', () {
    test('replaces resource ids while keeping static routes readable', () {
      expect(
        RequestTimingMetrics.normalizePath('/v1/orders/00000000-0000-4000-8000-000000000001'),
        '/v1/orders/{id}',
      );
      expect(
        RequestTimingMetrics.normalizePath('/v1/customers/42/statement'),
        '/v1/customers/{id}/statement',
      );
      expect(RequestTimingMetrics.normalizePath('/v1/orders/order-123'), '/v1/orders/{id}');
      expect(RequestTimingMetrics.normalizePath('/v1/items/item_9f3a'), '/v1/items/{id}');
      expect(
        RequestTimingMetrics.normalizePath('/v1/items/2f8c4e6a1b9d4f7e8a0b1c2d'),
        '/v1/items/{id}',
      );
      expect(RequestTimingMetrics.normalizePath('/v1/price-lists'), '/v1/price-lists');
      expect(RequestTimingMetrics.normalizePath('/v1/sales/cash-sale'), '/v1/sales/cash-sale');
      expect(RequestTimingMetrics.normalizePath('/v1/config'), '/v1/config');
    });

    test('drops the query string and fragment so no search term is kept', () {
      expect(
        RequestTimingMetrics.normalizePath('/v1/customers?search=someone@example.com#top'),
        '/v1/customers',
      );
      expect(RequestTimingMetrics.normalizePath(''), '/');
    });
  });

  group('rolling summaries', () {
    test('computes nearest-rank p50 and p95 per method and route', () {
      final RequestTimingMetrics metrics = RequestTimingMetrics();
      for (var ms = 1; ms <= 20; ms++) {
        metrics.record(
          method: 'get',
          path: '/v1/orders/abc-1?limit=1',
          duration: Duration(milliseconds: ms),
        );
      }

      final EndpointTiming timing = metrics.snapshot().single;
      expect(timing.method, 'GET');
      expect(timing.route, '/v1/orders/{id}');
      expect(timing.samples, 20);
      expect(timing.p50Ms, 10);
      expect(timing.p95Ms, 19);
      expect(timing.describe(), 'GET /v1/orders/{id} p50=10ms p95=19ms n=20');
    });

    test('keeps methods apart and bounds the window and route count', () {
      final RequestTimingMetrics metrics = RequestTimingMetrics(windowSize: 5, maxRoutes: 2);
      for (var ms = 1; ms <= 10; ms++) {
        metrics.record(
          method: 'GET',
          path: '/v1/orders',
          duration: Duration(milliseconds: ms),
        );
      }
      metrics.record(
        method: 'POST',
        path: '/v1/orders',
        duration: const Duration(milliseconds: 500),
      );
      metrics.record(method: 'GET', path: '/v1/config', duration: const Duration(milliseconds: 5));
      metrics.record(
        method: 'GET',
        path: '/v1/statements',
        duration: const Duration(milliseconds: 7),
      );

      expect(metrics.totalRecorded, 13);
      // The two oldest routes were evicted when the third distinct one arrived.
      expect(metrics.snapshot().map((t) => '${t.method} ${t.route}'), <String>[
        'GET /v1/config',
        'GET /v1/statements',
      ]);
      expect(metrics.timingFor(method: 'GET', path: '/v1/orders'), isNull);

      metrics.record(method: 'GET', path: '/v1/config', duration: const Duration(milliseconds: 5));
      final EndpointTiming config = metrics.timingFor(method: 'GET', path: '/v1/config')!;
      expect(config.samples, 2);
    });

    test('top returns the slowest p95 endpoints and clear resets', () {
      final RequestTimingMetrics metrics = RequestTimingMetrics();
      metrics.record(method: 'GET', path: '/v1/a', duration: const Duration(milliseconds: 10));
      metrics.record(method: 'GET', path: '/v1/b', duration: const Duration(milliseconds: 90));
      metrics.record(method: 'GET', path: '/v1/c', duration: const Duration(milliseconds: 40));

      expect(metrics.top(limit: 2).map((t) => t.route), <String>['/v1/b', '/v1/c']);
      expect(metrics.top(limit: 0), isEmpty);
      metrics.clear();
      expect(metrics.snapshot(), isEmpty);
      expect(metrics.totalRecorded, 0);
    });

    test('refuses an invalid window or route cap', () {
      expect(() => RequestTimingMetrics(windowSize: 0), throwsArgumentError);
      expect(() => RequestTimingMetrics(maxRoutes: 0), throwsArgumentError);
    });
  });

  group('interceptor', () {
    test('records successful requests and errors through BkdashHttp', () async {
      DateTime now = DateTime.utc(2026, 12, 22, 10);
      final RequestTimingMetrics timing = RequestTimingMetrics();
      final BkdashHttp http = BkdashHttp(
        baseUrl: Uri.parse('https://api.example'),
        logger: MemoryLogger(),
        clock: () => now,
        timingMetrics: timing,
        adapter: RecordingAdapter((RequestOptions request) {
          now = now.add(const Duration(milliseconds: 40));
          if (request.path.endsWith('/2')) {
            return jsonResponse(envelope('not_found'), statusCode: 404);
          }
          return jsonResponse(<String, Object?>{'ok': true});
        }),
      );
      addTearDown(http.dispose);

      await http.dio.get<Map<String, Object?>>('/v1/orders/00000000-0000-4000-8000-000000000001');
      await expectLater(
        http.dio.get<Map<String, Object?>>('/v1/orders/2'),
        throwsA(isA<NotFoundFailure>()),
      );

      final EndpointTiming order = http.timings.snapshot().single;
      expect(order.route, '/v1/orders/{id}');
      expect(order.samples, 2);
      expect(order.p95Ms, 40);
    });

    test('logs a periodic summary at info without identifiers or queries', () async {
      DateTime now = DateTime.utc(2026, 12, 22, 10);
      final RequestTimingMetrics metrics = RequestTimingMetrics();
      final MemoryLogger logger = MemoryLogger();
      final RequestTimingInterceptor interceptor = RequestTimingInterceptor(
        metrics,
        logger: logger,
        clock: () => now,
        logEvery: 2,
      );
      final RequestOptions options = RequestOptions(
        path: '/v1/orders/00000000-0000-4000-8000-000000000001?search=secret',
      );

      interceptor.onRequest(options, RequestInterceptorHandler());
      now = now.add(const Duration(milliseconds: 30));
      final Response<dynamic> response = Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
      );
      interceptor.onResponse(response, ResponseInterceptorHandler());
      expect(logger.records, isEmpty);

      interceptor.onRequest(options, RequestInterceptorHandler());
      now = now.add(const Duration(milliseconds: 50));
      interceptor.onResponse(
        Response<dynamic>(requestOptions: options, statusCode: 200),
        ResponseInterceptorHandler(),
      );

      final record = logger.records.single;
      expect(record.level, LogLevel.info);
      expect(record.message, 'api request timing');
      expect(record.fields, <String, Object?>{
        'method': 'GET',
        'route': '/v1/orders/{id}',
        'p50Ms': 30,
        'p95Ms': 50,
        'samples': 2,
      });
    });

    test('records an error even when the request failed before a response', () async {
      DateTime now = DateTime.utc(2026, 12, 22, 10);
      final RequestTimingMetrics metrics = RequestTimingMetrics();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.example'))
        ..interceptors.add(RequestTimingInterceptor(metrics, clock: () => now, logEvery: 0))
        ..httpClientAdapter = RecordingAdapter((RequestOptions request) {
          now = now.add(const Duration(milliseconds: 12));
          throw DioException.connectionError(requestOptions: request, reason: 'offline');
        });
      addTearDown(dio.close);

      await expectLater(dio.get<dynamic>('/v1/me'), throwsA(isA<DioException>()));

      expect(metrics.snapshot().single.p95Ms, 12);
    });
  });
}
