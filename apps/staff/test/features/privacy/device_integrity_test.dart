import 'dart:io';

import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_staff/features/privacy/application/privacy_providers.dart';
import 'package:bkdash_staff/features/privacy/data/device_integrity.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../support/staff_harness.dart';

final class _FakeDeviceIntegrity implements DeviceIntegrity {
  const _FakeDeviceIntegrity(this.rooted);

  final bool rooted;

  @override
  Future<bool> isRooted() async => rooted;
}

File _staffSource(String relative) {
  return <File>[File(relative), File('apps/staff/$relative')].firstWhere(
    (File file) => file.existsSync(),
    orElse: () => throw StateError('missing source file $relative'),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = PlatformDeviceIntegrity.channel;

  test('reads the rooted flag from the native channel', () async {
    final TestDefaultBinaryMessenger messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    MethodCall? seen;
    messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      seen = call;
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    expect(await const PlatformDeviceIntegrity().isRooted(), isTrue);
    expect(seen?.method, 'isRooted');
  });

  test('a channel error answers false so the warning never blocks', () async {
    final TestDefaultBinaryMessenger messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      throw PlatformException(code: 'unavailable');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    expect(await const PlatformDeviceIntegrity().isRooted(), isFalse);
  });

  test('a missing native channel answers false', () async {
    expect(await const PlatformDeviceIntegrity().isRooted(), isFalse);
  });

  testWidgets('a rooted device shows an informational warning on Home', (tester) async {
    await pumpStaff(
      tester,
      session: staffSession(),
      overrides: <Override>[
        deviceIntegrityProvider.overrideWithValue(const _FakeDeviceIntegrity(true)),
      ],
    );

    expect(find.byKey(const Key('root_warning')), findsOneWidget);
    expect(find.text('This device appears to be rooted'), findsOneWidget);
    expect(find.textContaining('This is only a warning'), findsOneWidget);
    // Informational only: the shell stays usable and is not replaced.
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('the root warning is translated in Arabic', (tester) async {
    await pumpStaff(
      tester,
      session: staffSession(),
      storedPreferences: AppPreferences.chosen(language: AppLanguage.ar),
      overrides: <Override>[
        deviceIntegrityProvider.overrideWithValue(const _FakeDeviceIntegrity(true)),
      ],
    );

    expect(find.byKey(const Key('root_warning')), findsOneWidget);
    expect(find.text('يبدو أن هذا الهاتف مُتجذَّر (root)'), findsOneWidget);
    expect(find.textContaining('هذا تنبيه فقط'), findsOneWidget);
  });

  testWidgets('an unrooted device shows no root warning', (tester) async {
    await pumpStaff(
      tester,
      session: staffSession(),
      overrides: <Override>[
        deviceIntegrityProvider.overrideWithValue(const _FakeDeviceIntegrity(false)),
      ],
    );

    expect(find.byKey(const Key('root_warning')), findsNothing);
  });

  test('the Android channel exposes the best-effort root check', () {
    final String activity = _staffSource(
      'android/app/src/main/kotlin/com/bkdash/tanks/staff/MainActivity.kt',
    ).readAsStringSync();
    expect(activity, contains('com.bkdash.tanks.staff/device_integrity'));
    expect(activity, contains('"isRooted"'));

    final String integrity = _staffSource(
      'android/app/src/main/kotlin/com/bkdash/tanks/staff/DeviceIntegrity.kt',
    ).readAsStringSync();
    for (final String indicator in <String>[
      'test-keys',
      '/system/bin/su',
      '/data/adb/magisk',
      'runCatching',
    ]) {
      expect(integrity, contains(indicator), reason: 'missing root indicator $indicator');
    }
  });
}
