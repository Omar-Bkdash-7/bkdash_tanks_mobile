import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/dev_server.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/memory_dev_server_store.dart';
import '../../support/staff_harness.dart';

void main() {
  ProviderContainer containerWith(DevServerStore store, {AppConfig? config}) {
    final container = ProviderContainer(
      overrides: <Override>[
        appConfigProvider.overrideWithValue(config ?? staffConfig()),
        devServerStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('DevServerOverrideController', () {
    test('loads the stored origin in a dev build and feeds the effective config', () async {
      final store = MemoryDevServerStore(Uri.parse('http://192.168.1.105:8081'));
      final container = containerWith(store);

      await container.read(devServerOverrideProvider.notifier).load(AppEnvironment.dev);

      expect(container.read(devServerOverrideProvider), Uri.parse('http://192.168.1.105:8081'));
      expect(
        container.read(effectiveAppConfigProvider).apiBaseUrl,
        Uri.parse('http://192.168.1.105:8081'),
      );
      expect(store.reads, 1);
    });

    test('ignores the stored origin outside a dev build', () async {
      final store = MemoryDevServerStore(Uri.parse('http://192.168.1.105:8081'));
      final container = containerWith(store, config: staffConfig('prod'));

      await container.read(devServerOverrideProvider.notifier).load(AppEnvironment.prod);

      expect(container.read(devServerOverrideProvider), isNull);
      expect(
        container.read(effectiveAppConfigProvider).apiBaseUrl,
        Uri.parse('https://api.bkdash.example'),
      );
      expect(store.reads, 0);
    });

    test('set stores the origin and applies it immediately', () async {
      final store = MemoryDevServerStore();
      final container = containerWith(store);
      final controller = container.read(devServerOverrideProvider.notifier);

      await controller.set(AppEnvironment.dev, Uri.parse('http://192.168.1.105:8081'));

      expect(store.stored, Uri.parse('http://192.168.1.105:8081'));
      expect(
        container.read(effectiveAppConfigProvider).apiBaseUrl,
        Uri.parse('http://192.168.1.105:8081'),
      );
    });

    test('set refuses to redirect a non-dev build', () async {
      final container = containerWith(MemoryDevServerStore(), config: staffConfig('prod'));

      await expectLater(
        container
            .read(devServerOverrideProvider.notifier)
            .set(AppEnvironment.prod, Uri.parse('http://192.168.1.105:8081')),
        throwsStateError,
      );

      expect(container.read(devServerOverrideProvider), isNull);
    });
  });

  group('StartupErrorScreen development panel', () {
    testWidgets('offers the stored origin in a dev build', (tester) async {
      final store = MemoryDevServerStore(Uri.parse('http://10.0.0.9:8081'));
      await pumpStaff(tester, failConfig: true, devServerStore: store);

      expect(find.byKey(const Key('dev_server_field')), findsOneWidget);
      expect(find.text('http://10.0.0.9:8081'), findsOneWidget);
    });

    testWidgets('is absent outside a dev build', (tester) async {
      await pumpStaff(tester, config: staffConfig('prod'), failConfig: true);

      expect(find.byKey(const Key('dev_server_field')), findsNothing);
    });

    testWidgets('persists a typed origin and retries the bootstrap', (tester) async {
      final store = MemoryDevServerStore();
      var attempts = 0;
      await pumpStaff(
        tester,
        devServerStore: store,
        systemConfigLoader: () async {
          attempts++;
          throw const NetworkFailure(message: 'offline');
        },
      );
      final int before = attempts;

      await tester.enterText(find.byKey(const Key('dev_server_field')), '192.168.1.105:8081');
      await tester.ensureVisible(find.byKey(const Key('dev_server_apply')));
      await tester.tap(find.byKey(const Key('dev_server_apply')));
      await tester.pumpAndSettle();

      expect(store.stored, Uri.parse('http://192.168.1.105:8081'));
      expect(attempts, greaterThan(before));
    });
  });
}
