import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';
import 'support/recording_adapter.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6, 9);

  test('the auth module must be supplied by the app', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      () => container.read(authModuleProvider),
      throwsA(
        isA<ProviderException>().having(
          (ProviderException exception) => exception.exception,
          'exception',
          isA<UnimplementedError>(),
        ),
      ),
    );
  });

  test('the session state provider mirrors the controller', () async {
    final module = AuthModule(
      baseUrl: Uri.parse('https://api.example'),
      logger: MemoryLogger(),
      store: MemorySessionStore(),
      clock: FixedClock(now),
      adapter: RecordingAdapter((_) => jsonResponse(<String, Object?>{})),
    );
    final container = ProviderContainer(overrides: [authModuleProvider.overrideWithValue(module)]);
    addTearDown(container.dispose);

    expect(container.read(sessionControllerProvider), same(module.controller));
    expect(container.read(sessionStateProvider), isA<SessionUnknown>());

    await container
        .read(sessionControllerProvider)
        .signIn(pair(expiresAt: now.add(const Duration(minutes: 15))));
    await pumpEventQueue();

    expect(container.read(sessionStateProvider), isA<SessionSignedIn>());
  });
}
