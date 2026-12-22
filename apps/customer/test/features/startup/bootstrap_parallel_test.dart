import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_customer/app/bootstrap.dart';
import 'package:bkdash_customer/app/dev_server.dart';
import 'package:bkdash_customer/app/providers.dart';
import 'package:bkdash_customer/features/preferences/application/preferences_controller.dart';
import 'package:bkdash_customer/features/preferences/data/preferences_store.dart';
import 'package:bkdash_customer/features/preferences/domain/app_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/memory_dev_server_store.dart';

final class _BlockingPreferencesStore implements PreferencesStore {
  _BlockingPreferencesStore(this._read);

  final Future<AppPreferences?> _read;

  @override
  Future<AppPreferences?> read() => _read;

  @override
  Future<void> write(AppPreferences preferences) async {}
}

void main() {
  test('bootstrap starts the config read while preferences are still loading', () async {
    final preferences = Completer<AppPreferences?>();
    var configStarted = false;
    final module = authModuleFor();
    addTearDown(module.dispose);

    final container = ProviderContainer(
      overrides: <Override>[
        appConfigProvider.overrideWithValue(configFor('dev')),
        authModuleProvider.overrideWith((ref) => module),
        preferencesStoreProvider.overrideWithValue(_BlockingPreferencesStore(preferences.future)),
        devServerStoreProvider.overrideWithValue(MemoryDevServerStore()),
        systemConfigProvider.overrideWith((ref) async {
          configStarted = true;
          return testConfig();
        }),
      ],
    );
    addTearDown(container.dispose);

    final bootstrap = container.read(bootstrapProvider.future);
    for (var i = 0; i < 10 && !configStarted; i++) {
      await Future<void>.delayed(Duration.zero);
    }

    expect(configStarted, isTrue, reason: 'the config read overlaps the preferences read');
    expect(preferences.isCompleted, isFalse);

    preferences.complete(const AppPreferences.chosen(language: AppLanguage.en));
    final result = await bootstrap;

    expect(result.systemConfig.contractVersion, '9.9.9');
    expect(container.read(preferencesProvider).language, AppLanguage.en);
  });
}
