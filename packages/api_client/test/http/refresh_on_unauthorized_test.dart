import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/http_support.dart';

void main() {
  test('a 401 refreshes once and replays with the rotated token', () async {
    var token = 'old';
    var refreshes = 0;
    final authorizations = <String?>[];
    final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
      accessToken: () async => token,
      onUnauthorized: () async {
        refreshes++;
        token = 'new';
        return true;
      },
      responder: (RequestOptions request) {
        authorizations.add(request.headers['Authorization'] as String?);
        if (request.headers['Authorization'] == 'Bearer old') {
          return jsonResponse(envelope('unauthorized'), statusCode: 401);
        }
        return jsonResponse(<String, Object?>{'ok': true});
      },
    );

    final response = await http.dio.get<dynamic>('/v1/items');

    expect(response.statusCode, 200);
    expect(refreshes, 1);
    expect(adapter.requests, hasLength(2));
    expect(authorizations, <String?>['Bearer old', 'Bearer new']);
  });

  test('a failed refresh leaves the original 401, without a replay', () async {
    final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
      token: 'old',
      onUnauthorized: () async => false,
      responder: (_) => jsonResponse(envelope('unauthorized'), statusCode: 401),
    );

    await expectLater(http.dio.get<dynamic>('/v1/items'), throwsA(isA<UnauthorizedFailure>()));
    expect(adapter.requests, hasLength(1));
  });

  test('a second 401 is not refreshed again', () async {
    var refreshes = 0;
    final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
      token: 'old',
      onUnauthorized: () async {
        refreshes++;
        return true;
      },
      responder: (_) => jsonResponse(envelope('unauthorized'), statusCode: 401),
    );

    await expectLater(http.dio.get<dynamic>('/v1/items'), throwsA(isA<UnauthorizedFailure>()));
    expect(refreshes, 1);
    expect(adapter.requests, hasLength(2));
  });

  test('an auth route answers its own 401, without a session refresh', () async {
    var refreshes = 0;
    final (:http, :adapter, logger: _, sleeps: _) = buildHttp(
      token: 'old',
      onUnauthorized: () async {
        refreshes++;
        return true;
      },
      responder: (_) => jsonResponse(envelope('otp_invalid'), statusCode: 401),
    );

    await expectLater(
      http.dio.post<dynamic>(
        '/v1/auth/otp/verify',
        data: <String, Object?>{'email': 'a@example.com', 'code': '123456'},
        options: Options(
          extra: <String, Object?>{AuthHeaderInterceptor.skipKey: true, Idempotency.skipKey: true},
        ),
      ),
      throwsA(isA<UnauthorizedFailure>()),
    );
    expect(refreshes, 0);
    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.single.headers['Authorization'], isNull);
    expect(adapter.requests.single.headers[Idempotency.header], isNull);
  });

  test('a request that carried no session token is not refreshed', () async {
    var refreshes = 0;
    final (:http, adapter: _, logger: _, sleeps: _) = buildHttp(
      accessToken: () async => null,
      onUnauthorized: () async {
        refreshes++;
        return true;
      },
      responder: (_) => jsonResponse(envelope('unauthorized'), statusCode: 401),
    );

    await expectLater(http.dio.get<dynamic>('/v1/items'), throwsA(isA<UnauthorizedFailure>()));
    expect(refreshes, 0);
  });
}
