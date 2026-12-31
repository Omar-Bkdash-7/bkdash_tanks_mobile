import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 9);
  late FixedClock clock;
  late MemorySessionStore store;
  late MemoryLogger logger;
  late TokenPair rotated;
  late int refreshes;
  late Future<TokenPair> Function(String refreshToken) onRefresh;

  SessionController controllerWith({Session? session}) {
    store = MemorySessionStore(session);
    return SessionController(
      store: store,
      clock: clock,
      logger: logger,
      refreshTokens: (refreshToken) {
        refreshes++;
        return onRefresh(refreshToken);
      },
    );
  }

  /// A signed-in controller whose access token is inside the refresh window.
  ///
  /// The session is restored fresh and the clock then moves past exp − 60 s, so
  /// a test acts on the state the app is really in when a 401 arrives.
  Future<SessionController> expired() async {
    final controller = controllerWith(session: sessionAt(now.add(const Duration(minutes: 5))));
    await controller.restore();
    clock.advance(const Duration(minutes: 4, seconds: 30));
    return controller;
  }

  setUp(() {
    clock = FixedClock(now);
    logger = MemoryLogger();
    refreshes = 0;
    rotated = pair(
      expiresAt: now.add(const Duration(minutes: 15)),
      access: '2',
      refresh: 'refresh-2',
    );
    onRefresh = (refreshToken) async => rotated;
  });

  group('restore', () {
    test('an empty store is a signed-out app, not an unknown state', () async {
      final controller = controllerWith();
      final states = <SessionState>[];
      final subscription = controller.states.listen(states.add);
      addTearDown(subscription.cancel);

      await controller.restore();
      await pumpEventQueue();

      expect(controller.state, isA<SessionSignedOut>());
      expect(states, [isA<SessionSignedOut>()]);
      expect(refreshes, 0);
    });

    test('a fresh pair is restored without a refresh', () async {
      final controller = controllerWith(session: sessionAt(now.add(const Duration(minutes: 5))));

      await controller.restore();

      expect(controller.state, isA<SessionSignedIn>());
      expect(refreshes, 0);
      expect(controller.session!.tokens.refreshToken, 'refresh-1');
    });

    test('an expired pair is refreshed before the first screen asks', () async {
      final controller = controllerWith(
        session: sessionAt(now.subtract(const Duration(minutes: 1))),
      );

      await controller.restore();

      expect(controller.state, isA<SessionSignedIn>());
      expect(refreshes, 1);
      expect(controller.session!.tokens.refreshToken, 'refresh-2');
      expect(store.session!.tokens.refreshToken, 'refresh-2');
    });

    test('an unreadable keystore is a signed-out app, with a warning', () async {
      final controller = controllerWith(session: sessionAt(now.add(const Duration(minutes: 5))));
      store.failNextRead = true;

      await controller.restore();

      expect(controller.state, isA<SessionSignedOut>());
      expect(logger.levels, [LogLevel.warning]);
      expect(logger.messages.single, contains('session store could not be read'));
    });

    test('offline keeps the session, and the state says it expired', () async {
      final controller = controllerWith(
        session: sessionAt(now.subtract(const Duration(minutes: 1))),
      );
      onRefresh = (refreshToken) async => throw const NetworkFailure();

      await controller.restore();

      expect(controller.state, isA<SessionExpired>());
      expect(controller.session!.userId, 'user-1');
      expect(store.clears, 0);
      expect(store.session, isNotNull);
    });
  });

  group('single flight', () {
    test('twenty concurrent callers make one refresh', () async {
      final controller = await expired();

      final tokens = await Future.wait([for (var i = 0; i < 20; i++) controller.accessToken()]);

      expect(refreshes, 1);
      expect(tokens.toSet(), hasLength(1));
      expect(tokens.first, contains('sig-2'));
    });

    test('a second refresh after the first completes is a new call', () async {
      final controller = await expired();
      await controller.accessToken();

      clock.advance(const Duration(minutes: 16));
      rotated = pair(
        expiresAt: clock.now().add(const Duration(minutes: 15)),
        access: '3',
        refresh: 'refresh-3',
      );
      await controller.accessToken();

      // Single flight shares one refresh; it does not keep a pair forever.
      expect(refreshes, 2);
    });

    test('a caller inside the window refreshes, one outside does not', () async {
      final controller = controllerWith(session: sessionAt(now.add(const Duration(minutes: 5))));
      await controller.restore();

      await controller.accessToken();
      expect(refreshes, 0);

      clock.advance(const Duration(minutes: 4, seconds: 30));
      await controller.accessToken();
      expect(refreshes, 1);
    });
  });

  group('persist before release', () {
    test('the disk holds the old pair while the server has not answered', () async {
      final controller = await expired();
      String? onDiskDuringRefresh;
      onRefresh = (refreshToken) async {
        onDiskDuringRefresh = store.session!.tokens.refreshToken;
        return rotated;
      };

      await controller.accessToken();

      expect(onDiskDuringRefresh, 'refresh-1');
      expect(store.session!.tokens.refreshToken, 'refresh-2');
    });

    test('a kill right after the refresh leaves a working session', () async {
      final controller = await expired();
      await controller.accessToken();
      await controller.dispose();

      // The process died after the server rotated; the next launch reads the
      // pair the store kept, not the one the server just retired.
      final restarted = MemorySessionStore(store.session);
      final afterKill = SessionController(
        store: restarted,
        clock: clock,
        logger: logger,
        refreshTokens: (refreshToken) async => throw StateError('no second refresh'),
      );

      await afterKill.restore();

      expect(afterKill.state, isA<SessionSignedIn>());
      expect(afterKill.session!.tokens.refreshToken, 'refresh-2');
    });
  });

  group('failure policy', () {
    test('a revoked family ends in a clean sign-out with a notice', () async {
      final controller = await expired();
      onRefresh = (refreshToken) async => throw const UnauthorizedFailure(correlationId: 'corr-1');

      await expectLater(controller.refresh(), throwsA(isA<UnauthorizedFailure>()));

      final state = controller.state;
      expect(state, isA<SessionSignedOut>());
      expect((state as SessionSignedOut).notice!.reason, SessionLostReason.revoked);
      expect(state.notice!.correlationId, 'corr-1');
      expect(store.clears, 1);
      expect(store.session, isNull);
    });

    test('a pair that cannot be stored ends the session, never half a rotation', () async {
      // The write that follows the rotation fails: the old refresh token is
      // already dead on the server, so the session cannot be recovered.
      final failing = MemorySessionStore(sessionAt(now.add(const Duration(minutes: 5))));
      final controller = SessionController(
        store: failing,
        clock: clock,
        logger: logger,
        refreshTokens: (refreshToken) async => rotated,
      );
      await controller.restore();
      clock.advance(const Duration(minutes: 4, seconds: 30));
      failing.failNextWrite = true;

      await expectLater(controller.refresh(), throwsA(isA<UnauthorizedFailure>()));

      final state = controller.state;
      expect(state, isA<SessionSignedOut>());
      expect((state as SessionSignedOut).notice!.reason, SessionLostReason.refused);
      expect(failing.clears, 1);
      expect(failing.session, isNull);
    });

    test('a refresh answer this build cannot read ends the session as refused', () async {
      final controller = await expired();
      onRefresh = (refreshToken) async => throw const FormatException('not a pair');

      await expectLater(controller.refresh(), throwsA(isA<UnauthorizedFailure>()));

      final state = controller.state;
      expect(state, isA<SessionSignedOut>());
      expect((state as SessionSignedOut).notice!.reason, SessionLostReason.refused);
      expect(store.clears, 1);
      expect(store.session, isNull);
    });

    test('a timeout is offline too: the session stays', () async {
      final controller = await expired();
      onRefresh = (refreshToken) async => throw const TimeoutFailure();

      await expectLater(controller.refresh(), throwsA(isA<TimeoutFailure>()));

      // The access token is still inside its window, so the state stays signed
      // in: the failure belongs to the request, not to the session.
      expect(controller.state, isA<SessionSignedIn>());
      expect(controller.session, isNotNull);
      expect(store.clears, 0);
      expect(store.session, isNotNull);
    });

    test('a server failure keeps an expired session without re-emitting it', () async {
      onRefresh = (refreshToken) async => throw const ServerFailure();
      final controller = controllerWith(
        session: sessionAt(now.subtract(const Duration(minutes: 1))),
      );
      final states = <SessionState>[];
      final subscription = controller.states.listen(states.add);
      addTearDown(subscription.cancel);

      await controller.restore();
      await expectLater(controller.refresh(), throwsA(isA<ServerFailure>()));
      await pumpEventQueue();

      // Re-emitting the equivalent state wakes every watcher, and a watcher
      // that reads the API on a session change starts another refresh.
      expect(controller.state, isA<SessionExpired>());
      expect(states.whereType<SessionExpired>(), hasLength(1));
    });

    test('a rotated token this build cannot read signs the user out', () async {
      final controller = await expired();
      rotated = TokenPair(
        accessToken: 'not-a-jwt',
        refreshToken: 'refresh-2',
        accessExpiresAt: now.add(const Duration(minutes: 15)),
      );

      await expectLater(controller.refresh(), throwsA(isA<UnauthorizedFailure>()));

      expect(controller.state, isA<SessionSignedOut>());
      expect(store.clears, 1);
    });

    test('signOut clears the store even when the keystore refuses', () async {
      final controller = controllerWith(session: sessionAt(now.add(const Duration(minutes: 5))));
      await controller.restore();
      store.failNextClear = true;

      await controller.signOut();

      expect(controller.state, isA<SessionSignedOut>());
      expect(logger.levels, contains(LogLevel.error));
    });

    test('no token reaches the log, on any path', () async {
      final controller = await expired();
      onRefresh = (refreshToken) async => throw const UnauthorizedFailure(correlationId: 'corr-1');

      await expectLater(controller.refresh(), throwsA(isA<AppFailure>()));

      final logged = logger.messages.join(' ');
      expect(logged, isNot(contains('refresh-1')));
      expect(logged, isNot(contains('sig-1')));
      expect(logged, contains('revoked'));
    });
  });

  group('sign in and resume', () {
    test('signIn stores the pair before it publishes the session', () async {
      final controller = controllerWith();
      final states = <SessionState>[];
      final subscription = controller.states.listen(states.add);
      addTearDown(subscription.cancel);

      await controller.signIn(pair(expiresAt: now.add(const Duration(minutes: 15))));
      await pumpEventQueue();

      expect(controller.state, isA<SessionSignedIn>());
      expect(store.session!.tokens.refreshToken, 'refresh-1');
      expect(states, [isA<SessionSignedIn>()]);
    });

    test('applyClaims stores the new permissions without rotating the pair', () async {
      final controller = controllerWith(session: sessionAt(now.add(const Duration(minutes: 15))));
      await controller.restore();

      final updated = TokenClaims.fromJson(
        claims(permissions: <String>['sales:read', 'inventory:read']),
      );
      await controller.applyClaims(updated);

      expect(controller.session!.permissions, contains(Permission.inventoryRead));
      expect(store.session!.permissions, contains(Permission.inventoryRead));
      expect(store.session!.tokens.refreshToken, 'refresh-1');
      expect(refreshes, 0);
    });

    test('applyClaims preserves the expired state', () async {
      onRefresh = (refreshToken) async => throw const NetworkFailure();
      final controller = controllerWith(
        session: sessionAt(now.subtract(const Duration(minutes: 1))),
      );
      await controller.restore();
      expect(controller.state, isA<SessionExpired>());

      await controller.applyClaims(
        TokenClaims.fromJson(claims(permissions: <String>['sales:read', 'inventory:read'])),
      );

      expect(controller.state, isA<SessionExpired>());
      expect(controller.session!.permissions, contains(Permission.inventoryRead));
    });

    test('a resume outside the window does not rotate the pair', () async {
      final controller = controllerWith(session: sessionAt(now.add(const Duration(minutes: 5))));
      await controller.restore();

      await controller.resumed();

      expect(refreshes, 0);
    });

    test('a resume inside the window refreshes once', () async {
      final controller = controllerWith(session: sessionAt(now.add(const Duration(seconds: 90))));
      await controller.restore();
      clock.advance(const Duration(minutes: 1));

      await controller.resumed();

      expect(refreshes, 1);
    });

    test('a resume and a request inside the window share one refresh', () async {
      final controller = controllerWith(session: sessionAt(now.add(const Duration(seconds: 90))));
      await controller.restore();
      clock.advance(const Duration(minutes: 1));

      final gate = Completer<TokenPair>();
      onRefresh = (refreshToken) => gate.future;

      final resume = controller.resumed();
      final token = controller.accessToken();

      expect(refreshes, 1);
      gate.complete(rotated);
      await resume;
      expect(await token, contains('sig-2'));
      expect(refreshes, 1);
    });
  });

  group('concurrent session changes', () {
    test('a claims write racing a rotation cannot put the old refresh token back', () async {
      final controller = await expired();
      final rotationGate = Completer<TokenPair>();
      onRefresh = (refreshToken) => rotationGate.future;

      final rotation = controller.refresh();

      final writeEntered = Completer<void>();
      final releaseWrite = Completer<void>();
      store.beforeWrite = (session) async {
        store.beforeWrite = null;
        writeEntered.complete();
        await releaseWrite.future;
      };

      final updated = TokenClaims.fromJson(
        claims(permissions: <String>['sales:read', 'inventory:read']),
      );
      final claimsUpdate = controller.applyClaims(updated);
      await writeEntered.future;

      // The refresh answer is ready while the claims write is still held open.
      rotationGate.complete(rotated);
      await pumpEventQueue();
      releaseWrite.complete();

      await claimsUpdate;
      final refreshed = await rotation;

      expect(refreshed.tokens.refreshToken, 'refresh-2');
      expect(controller.session!.tokens.refreshToken, 'refresh-2');
      expect(store.session!.tokens.refreshToken, 'refresh-2');
      expect(store.writes.map((session) => session.tokens.refreshToken), [
        'refresh-1',
        'refresh-2',
      ]);
    });

    test('claims applied after a rotation keep the rotated pair', () async {
      final controller = await expired();
      await controller.refresh();

      await controller.applyClaims(
        TokenClaims.fromJson(claims(permissions: <String>['sales:read', 'inventory:read'])),
      );

      expect(controller.session!.tokens.refreshToken, 'refresh-2');
      expect(store.session!.tokens.refreshToken, 'refresh-2');
      expect(controller.session!.permissions, contains(Permission.inventoryRead));
    });

    test('claims from a previous session are refused after a new login', () async {
      final controller = controllerWith(session: sessionAt(now.add(const Duration(minutes: 5))));
      await controller.restore();
      final oldClaims = controller.session!.claims;

      await controller.signIn(
        pair(
          expiresAt: now.add(const Duration(minutes: 15)),
          access: 'new-1',
          refresh: 'refresh-new',
          sid: 'sid-2',
        ),
      );

      await expectLater(controller.applyClaims(oldClaims), throwsA(isA<UnauthorizedFailure>()));

      expect(controller.session!.sid, 'sid-2');
      expect(store.session!.tokens.refreshToken, 'refresh-new');
      expect(store.writes.map((session) => session.tokens.refreshToken), ['refresh-new']);
    });

    test('signing out during a rotation does not resurrect the session', () async {
      final controller = await expired();
      final gate = Completer<TokenPair>();
      onRefresh = (refreshToken) => gate.future;

      final rotation = controller.refresh();
      final rotationFailed = expectLater(rotation, throwsA(isA<UnauthorizedFailure>()));

      await controller.signOut();
      gate.complete(rotated);

      await rotationFailed;
      expect(controller.state, isA<SessionSignedOut>());
      expect((controller.state as SessionSignedOut).notice, isNull);
      expect(store.session, isNull);
      expect(store.clears, 1);
      expect(store.writes, isEmpty);
    });

    test('a revoked rotation after sign-out leaves no notice and no extra wipe', () async {
      final controller = await expired();
      final gate = Completer<TokenPair>();
      onRefresh = (refreshToken) => gate.future;

      final rotation = controller.refresh();
      final rotationFailed = expectLater(rotation, throwsA(isA<UnauthorizedFailure>()));

      await controller.signOut();
      gate.completeError(const UnauthorizedFailure(correlationId: 'corr-old'));

      await rotationFailed;
      final state = controller.state as SessionSignedOut;
      expect(state.notice, isNull);
      expect(store.clears, 1);
      expect(logger.messages.join(' '), isNot(contains('revoked')));
    });

    test('a network failure of an old rotation cannot sign the user back in', () async {
      final controller = await expired();
      final gate = Completer<TokenPair>();
      onRefresh = (refreshToken) => gate.future;

      final rotation = controller.refresh();
      final rotationFailed = expectLater(rotation, throwsA(isA<NetworkFailure>()));

      await controller.signOut();
      gate.completeError(const NetworkFailure());

      await rotationFailed;
      expect(controller.state, isA<SessionSignedOut>());
      expect((controller.state as SessionSignedOut).notice, isNull);
      expect(store.clears, 1);
    });

    test('a login during an old rotation gets its own single-flight refresh', () async {
      final controller = await expired();
      final oldGate = Completer<TokenPair>();
      final newGate = Completer<TokenPair>();
      final calls = <String>[];
      onRefresh = (refreshToken) {
        calls.add(refreshToken);
        return refreshToken == 'refresh-1' ? oldGate.future : newGate.future;
      };

      final oldRotation = controller.refresh();
      final oldFailed = expectLater(oldRotation, throwsA(isA<UnauthorizedFailure>()));

      await controller.signIn(
        pair(
          expiresAt: now.add(const Duration(minutes: 15)),
          access: 'new-1',
          refresh: 'refresh-new',
          sid: 'sid-2',
        ),
      );
      expect(store.session!.tokens.refreshToken, 'refresh-new');

      final newRotation = controller.refresh();
      final joined = controller.refresh();
      expect(calls, ['refresh-1', 'refresh-new']);

      // The old rotation finishing must neither overwrite the new session nor
      // clear the new in-flight refresh from the single-flight slot.
      oldGate.complete(rotated);
      await oldFailed;
      expect(controller.session!.tokens.refreshToken, 'refresh-new');
      expect(store.session!.tokens.refreshToken, 'refresh-new');

      final joinedAgain = controller.refresh();
      expect(calls, ['refresh-1', 'refresh-new']);

      newGate.complete(
        pair(
          expiresAt: now.add(const Duration(minutes: 15)),
          access: 'new-2',
          refresh: 'refresh-new-2',
          sid: 'sid-2',
        ),
      );
      final results = await Future.wait<Session>([newRotation, joined, joinedAgain]);
      expect(results.map((session) => session.tokens.refreshToken).toSet(), {'refresh-new-2'});
      expect(controller.session!.tokens.refreshToken, 'refresh-new-2');
      expect(store.session!.tokens.refreshToken, 'refresh-new-2');
    });
  });
}
