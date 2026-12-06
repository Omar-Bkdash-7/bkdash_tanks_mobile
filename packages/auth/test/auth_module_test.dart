import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';
import 'support/recording_adapter.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6, 9);
  late FixedClock clock;
  late MemoryLogger logger;

  AuthModule moduleWith(RecordingAdapter adapter, {SessionStore? store}) {
    final module = AuthModule(
      baseUrl: Uri.parse('https://api.example'),
      logger: logger,
      store: store ?? MemorySessionStore(),
      clock: clock,
      adapter: adapter,
    );
    addTearDown(module.dispose);
    return module;
  }

  setUp(() {
    clock = FixedClock(now);
    logger = MemoryLogger();
  });

  test('one 401 refreshes, persists the rotation and retries once', () async {
    final store = MemorySessionStore(sessionAt(now.add(const Duration(minutes: 15))));
    final oldAccess = store.session!.tokens.accessToken;
    final rotated = pair(
      expiresAt: now.add(const Duration(minutes: 15)),
      access: '2',
      refresh: 'refresh-2',
    );
    var meCalls = 0;
    var refreshCalls = 0;
    final adapter = RecordingAdapter((RequestOptions request) {
      if (request.path == '/v1/auth/refresh') {
        refreshCalls++;
        return jsonResponse(
          pairJson(accessToken: rotated.accessToken, refreshToken: rotated.refreshToken),
        );
      }
      if (request.path == '/v1/auth/me') {
        meCalls++;
        final auth = request.headers['Authorization'];
        if (auth == 'Bearer $oldAccess') {
          return jsonResponse(
            errorEnvelope('unauthorized', correlationId: 'c-401'),
            statusCode: 401,
          );
        }
        if (auth == 'Bearer ${rotated.accessToken}') {
          return jsonResponse(<String, Object?>{
            'sub': 'user-1',
            'role': 'STAFF',
            'permissions': <String>['sales:read'],
            'sid': 'sid-1',
          });
        }
        return jsonResponse(errorEnvelope('unauthorized'), statusCode: 401);
      }
      return jsonResponse(errorEnvelope('not_found'), statusCode: 404);
    });

    final module = moduleWith(adapter, store: store);
    await module.controller.restore();

    final claims = await module.repository.me();

    expect(claims.userId, 'user-1');
    expect(meCalls, 2);
    expect(refreshCalls, 1);
    expect(store.session!.tokens.refreshToken, rotated.refreshToken);
    expect(module.controller.session!.tokens.refreshToken, rotated.refreshToken);
  });

  test('twenty parallel 401s trigger exactly one refresh', () async {
    final store = MemorySessionStore(sessionAt(now.add(const Duration(minutes: 15))));
    final oldAccess = store.session!.tokens.accessToken;
    final rotated = pair(
      expiresAt: now.add(const Duration(minutes: 15)),
      access: '2',
      refresh: 'refresh-2',
    );
    var refreshCalls = 0;
    var itemCalls = 0;
    final adapter = RecordingAdapter((RequestOptions request) {
      if (request.path == '/v1/auth/refresh') {
        refreshCalls++;
        return jsonResponse(
          pairJson(accessToken: rotated.accessToken, refreshToken: rotated.refreshToken),
        );
      }
      if (request.path == '/v1/items') {
        itemCalls++;
        final auth = request.headers['Authorization'];
        if (auth == 'Bearer $oldAccess') {
          return jsonResponse(errorEnvelope('unauthorized'), statusCode: 401);
        }
        if (auth == 'Bearer ${rotated.accessToken}') {
          return jsonResponse(<String, Object?>{'items': <Object?>[]});
        }
        return jsonResponse(errorEnvelope('unauthorized'), statusCode: 401);
      }
      return jsonResponse(errorEnvelope('not_found'), statusCode: 404);
    });

    final module = moduleWith(adapter, store: store);
    await module.controller.restore();

    final responses = await Future.wait(<Future<Response<dynamic>>>[
      for (var i = 0; i < 20; i++) module.http.dio.get<dynamic>('/v1/items'),
    ]);

    expect(responses.every((response) => response.statusCode == 200), isTrue);
    expect(refreshCalls, 1);
    expect(itemCalls, 40);
  });

  test('a revoked refresh token wipes the session and leaves the 401', () async {
    final store = MemorySessionStore(sessionAt(now.add(const Duration(minutes: 15))));
    final adapter = RecordingAdapter((RequestOptions request) {
      if (request.path == '/v1/auth/refresh') {
        return jsonResponse(
          errorEnvelope('unauthorized', correlationId: 'c-revoked'),
          statusCode: 401,
        );
      }
      if (request.path == '/v1/auth/me') {
        return jsonResponse(errorEnvelope('unauthorized'), statusCode: 401);
      }
      return jsonResponse(errorEnvelope('not_found'), statusCode: 404);
    });

    final module = moduleWith(adapter, store: store);
    await module.controller.restore();

    await expectLater(module.repository.me(), throwsA(isA<UnauthorizedFailure>()));

    expect(store.clears, 1);
    expect(module.controller.state, isA<SessionSignedOut>());
    final notice = (module.controller.state as SessionSignedOut).notice;
    expect(notice?.reason, SessionLostReason.revoked);
    expect(notice?.correlationId, 'c-revoked');
  });

  test('signOut sends the refresh token and clears the session', () async {
    final store = MemorySessionStore(sessionAt(now.add(const Duration(minutes: 15))));
    final adapter = RecordingAdapter((RequestOptions request) {
      if (request.path == '/v1/auth/logout') {
        return jsonResponse(<String, Object?>{'ok': true});
      }
      return jsonResponse(errorEnvelope('not_found'), statusCode: 404);
    });

    final module = moduleWith(adapter, store: store);
    await module.controller.restore();

    await module.signOut();

    expect(adapter.requests.single.path, '/v1/auth/logout');
    expect(adapter.requests.single.data, contains('refresh-1'));
    expect(store.clears, 1);
    expect(module.controller.state, isA<SessionSignedOut>());
  });

  test('signOut wipes the session even when the server call fails', () async {
    final store = MemorySessionStore(sessionAt(now.add(const Duration(minutes: 15))));
    final adapter = RecordingAdapter((RequestOptions request) {
      if (request.path == '/v1/auth/logout') {
        return jsonResponse(errorEnvelope('server'), statusCode: 500);
      }
      return jsonResponse(errorEnvelope('not_found'), statusCode: 404);
    });

    final module = moduleWith(adapter, store: store);
    await module.controller.restore();

    await module.signOut();

    expect(store.clears, 1);
    expect(module.controller.state, isA<SessionSignedOut>());
  });
}
