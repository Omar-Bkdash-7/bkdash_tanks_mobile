import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_customer/app/dev_server.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/memory_dev_server_store.dart';

void main() {
  ProviderContainer containerWith(DevServerStore store, {AppConfig? config}) {
    final container = ProviderContainer(
      overrides: <Override>[
        appConfigProvider.overrideWithValue(config ?? configFor('dev')),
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
      final container = containerWith(store, config: configFor('prod'));

      await container.read(devServerOverrideProvider.notifier).load(AppEnvironment.prod);

      expect(container.read(devServerOverrideProvider), isNull);
      expect(container.read(effectiveAppConfigProvider).apiBaseUrl, Uri.parse('https://api.test'));
      expect(store.reads, 0);
    });

    test('drops a stored value that is not an http origin', () async {
      final store = MemoryDevServerStore(Uri.parse('ftp://192.168.1.105:21'));
      final container = containerWith(store);

      await container.read(devServerOverrideProvider.notifier).load(AppEnvironment.dev);

      expect(container.read(devServerOverrideProvider), isNull);
      expect(store.stored, isNull);
      expect(store.writes, 1);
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
      final container = containerWith(MemoryDevServerStore(), config: configFor('prod'));

      await expectLater(
        container
            .read(devServerOverrideProvider.notifier)
            .set(AppEnvironment.prod, Uri.parse('http://192.168.1.105:8081')),
        throwsStateError,
      );

      expect(container.read(devServerOverrideProvider), isNull);
      expect(container.read(effectiveAppConfigProvider).apiBaseUrl, Uri.parse('https://api.test'));
    });

    test('keeps the override for the session when the write fails', () async {
      final container = containerWith(_FailingWriteStore());
      final controller = container.read(devServerOverrideProvider.notifier);

      await controller.set(AppEnvironment.dev, Uri.parse('http://192.168.1.105:8081'));

      expect(container.read(devServerOverrideProvider), Uri.parse('http://192.168.1.105:8081'));
    });

    test('parse accepts a bare host and rejects malformed input', () {
      expect(
        DevServerOverrideController.parse('192.168.1.105:8081'),
        Uri.parse('http://192.168.1.105:8081'),
      );
      expect(
        DevServerOverrideController.parse(' https://api.test '),
        Uri.parse('https://api.test'),
      );
      expect(DevServerOverrideController.parse(''), isNull);
      expect(DevServerOverrideController.parse('http://'), isNull);
      expect(DevServerOverrideController.parse('ftp://192.168.1.105'), isNull);
    });
  });

  group('StartupErrorScreen development panel', () {
    testWidgets('keeps an override equal to the compiled origin on a failed read', (tester) async {
      final store = MemoryDevServerStore(Uri.parse('https://api.test'));
      await pumpCustomer(tester, failConfig: true, devServerStore: store);

      expect(find.byKey(const Key('dev_server_field')), findsOneWidget);
      expect(find.text('https://api.test'), findsOneWidget);
      expect(store.stored, Uri.parse('https://api.test'));
    });

    testWidgets('drops a stale saved origin and retries the compiled origin', (tester) async {
      final store = MemoryDevServerStore(Uri.parse('http://10.0.0.9:8081'));
      var attempts = 0;
      await pumpCustomer(
        tester,
        devServerStore: store,
        systemConfigLoader: () async {
          attempts++;
          if (attempts == 1) throw const NetworkFailure(message: 'offline');
          return testConfig();
        },
      );

      expect(attempts, 2);
      expect(store.stored, isNull);
      expect(find.byKey(const Key('dev_server_field')), findsNothing);
    });

    testWidgets('shows the compiled origin when both saved and compiled fail', (tester) async {
      final store = MemoryDevServerStore(Uri.parse('http://10.0.0.9:8081'));
      var attempts = 0;
      await pumpCustomer(
        tester,
        devServerStore: store,
        systemConfigLoader: () async {
          attempts++;
          throw const NetworkFailure(message: 'offline');
        },
      );

      expect(attempts, 2);
      expect(store.stored, isNull);
      expect(find.byKey(const Key('dev_server_field')), findsOneWidget);
      expect(find.text('https://api.test'), findsOneWidget);
      expect(find.byKey(const Key('dev_server_reset')), findsNothing);
    });

    testWidgets('is absent outside a dev build', (tester) async {
      await pumpCustomer(tester, appConfig: configFor('prod'), failConfig: true);

      expect(find.byKey(const Key('dev_server_field')), findsNothing);
    });

    testWidgets('persists a typed origin and retries the bootstrap', (tester) async {
      final store = MemoryDevServerStore();
      var attempts = 0;
      await pumpCustomer(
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

    testWidgets('rejects a malformed origin without persisting', (tester) async {
      final store = MemoryDevServerStore();
      await pumpCustomer(tester, failConfig: true, devServerStore: store);

      await tester.enterText(find.byKey(const Key('dev_server_field')), 'not a url');
      await tester.ensureVisible(find.byKey(const Key('dev_server_apply')));
      await tester.tap(find.byKey(const Key('dev_server_apply')));
      await tester.pump();

      expect(store.writes, 0);
      expect(find.text('Enter a valid address such as http://192.168.1.10:8081'), findsOneWidget);
    });
  });
}

/// A store whose writes always fail, like a device with a full or corrupt disk.
final class _FailingWriteStore implements DevServerStore {
  @override
  Future<Uri?> read() async => null;

  @override
  Future<void> write(Uri? value) async => throw StateError('database is locked');
}
