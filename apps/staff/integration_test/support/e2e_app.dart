import 'dart:async';

import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/app.dart';
import 'package:bkdash_staff/app/dev_server.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/app_lock/application/app_lock_controller.dart';
import 'package:bkdash_staff/features/app_lock/data/device_authenticator.dart';
import 'package:bkdash_staff/features/hr/application/attendance_controller.dart';
import 'package:bkdash_staff/features/hr/data/attendance_draft_store.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/data/stocktake_draft_store.dart';
import 'package:bkdash_staff/features/preferences/application/preferences_controller.dart';
import 'package:bkdash_staff/features/preferences/data/preferences_store.dart';
import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'e2e_environment.dart';

/// Signs [email] in through the real auth module with an OTP from the mailbox,
/// then mounts the real staff app with the real network stack and only the
/// storage seams a disposable journey needs: an in-memory session, seeded
/// language and preferences, fresh in-memory drafts and no device lock.
///
/// The refreshed session, router, providers, screens, generated clients and
/// error mapping are the shipped ones. Nothing here fakes a response.
///
/// Signing in through the repository (rather than the OTP form) keeps a nightly
/// matrix that reuses one account from racing the customer journey's OTP; the
/// OTP form itself is covered by the auth widget tests and C5.4.
Future<ProviderContainer> launchStaffE2EApp(
  WidgetTester tester,
  E2EEnvironment environment,
  String email,
  E2EMailbox mailbox,
) async {
  final AuthModule module = await signInStaffModule(environment, email, mailbox);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        ...staffAppOverrides(environment.config),
        authStackProvider.overrideWithValue(module),
        preferencesStoreProvider.overrideWithValue(
          _SeededPreferencesStore(AppPreferences.chosen(language: environment.language)),
        ),
        devServerStoreProvider.overrideWithValue(const _NoDevServerStore()),
        deviceAuthenticatorProvider.overrideWithValue(const _NoDeviceAuthenticator()),
        stocktakeDraftStoreProvider.overrideWithValue(_MemoryStocktakeDraftStore()),
        attendanceDraftStoreProvider.overrideWithValue(_MemoryAttendanceDraftStore()),
      ],
      child: const BkdashStaffApp(),
    ),
  );

  await waitFor(
    tester,
    find.byType(NavigationBar),
    timeout: const Duration(seconds: 120),
    description: 'the signed-in staff shell',
  );
  return ProviderScope.containerOf(tester.element(find.byType(BkdashStaffApp)));
}

/// A separate signed-in client of the live gateway, for a fixture another role
/// owns (for example the warehouse account creating a test-owned item). The
/// module is disposed with the test.
Future<AuthModule> signInStaffModule(
  E2EEnvironment environment,
  String email,
  E2EMailbox mailbox,
) async {
  final AuthModule module = AuthModule(
    baseUrl: environment.config.apiBaseUrl,
    logger: const NoopLogger(),
    store: SecureSessionStore(
      storage: InMemorySecureStorage(),
      environment: environment.config.environment,
    ),
    clock: const SystemClock(),
  );
  addTearDown(module.dispose);
  await signInStaff(module, email, mailbox);
  return module;
}

/// Requests a code, reads it from the mailbox and opens the session on [module].
Future<void> signInStaff(AuthModule module, String email, E2EMailbox mailbox) async {
  final Set<String> seen = await mailbox.messageIds(email);
  try {
    await module.repository.requestOtp(email);
  } on RateLimitedFailure catch (failure) {
    await Future<void>.delayed(failure.retryAfter + const Duration(seconds: 1));
    await module.repository.requestOtp(email);
  }
  final String code = await mailbox.waitForCode(email, skipIds: seen);
  final TokenPair pair = await module.repository.verifyOtp(email: email, code: code);
  await module.controller.signIn(pair);
}

/// Pumps in real time until [finder] finds something.
///
/// `pumpAndSettle` is not usable here: the app polls and lists can stay
/// non-terminal, so an animation may legitimately never settle.
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
  String? description,
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  throw TestFailure(
    'timed out after ${timeout.inSeconds}s waiting for '
    '${description ?? finder.toString()}',
  );
}

Future<void> waitForKey(
  WidgetTester tester,
  String key, {
  Duration timeout = const Duration(seconds: 30),
}) {
  return waitFor(tester, find.byKey(Key(key)), timeout: timeout, description: 'key "$key"');
}

/// Pumps real time until [condition] is true; a throwing check counts as false
/// until the deadline, so a transient read failure is retried.
Future<void> waitUntil(
  WidgetTester tester,
  FutureOr<bool> Function() condition, {
  Duration timeout = const Duration(seconds: 60),
  required String description,
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  Object? lastError;
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    try {
      if (await condition()) return;
    } on Object catch (error) {
      lastError = error;
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
  throw TestFailure(
    'timed out after ${timeout.inSeconds}s waiting for $description'
    '${lastError == null ? '' : ' (last error: $lastError)'}',
  );
}

/// Pumps until one of [keys] exists and returns the first that does.
Future<String> waitForAnyKey(
  WidgetTester tester,
  List<String> keys, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    for (final String key in keys) {
      if (find.byKey(Key(key)).evaluate().isNotEmpty) return key;
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  throw TestFailure('timed out after ${timeout.inSeconds}s waiting for any of ${keys.join(', ')}');
}

/// Whether a hit test at the widget's centre actually reaches it (or one of
/// its render descendants). A snackbar, a sheet still sliding in or an IME can
/// sit on top of the target, and a tap there would silently miss.
bool _isHittable(WidgetTester tester, Finder finder) {
  final List<Element> candidates = finder.evaluate().toList();
  if (candidates.isEmpty) return false;
  // The last matching element is the one tap() would use via .single; all
  // callers pass a unique key or `.last` already.
  final RenderObject? box = candidates.last.renderObject;
  if (box is! RenderBox || !box.hasSize) return false;
  final Offset center = box.localToGlobal(box.size.center(Offset.zero));
  final HitTestResult result = tester.hitTestOnBinding(center);
  for (final HitTestEntry entry in result.path) {
    final HitTestTarget target = entry.target;
    if (target == box) return true;
    if (target is RenderObject) {
      for (RenderObject? current = target.parent; current != null; current = current.parent) {
        if (current == box) return true;
      }
    }
  }
  return false;
}

/// Pumps real frames until [finder] is on screen and unobscured.
Future<bool> _waitHittable(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 8),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (true) {
    if (_isHittable(tester, finder)) return true;
    if (!DateTime.now().isBefore(deadline)) return false;
    await tester.pump(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

/// Scrolls [finder] into view and taps it, dismissing the keyboard first so the
/// tap reaches the button rather than the IME.
Future<void> tapFinder(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 150));
  await Future<void>.delayed(const Duration(milliseconds: 150));
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 150));
  await _waitHittable(tester, finder);
  await tester.tap(finder, warnIfMissed: false);
  await tester.pump(const Duration(milliseconds: 150));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  for (int attempt = 0; attempt < 6; attempt++) {
    // Dismiss the IME first: on a phone it covers half the screen, and a lazy
    // list can cull rows below it once focus changes.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 150));
    await Future<void>.delayed(const Duration(milliseconds: 150));
    Finder finder = find.byKey(Key(key));
    if (finder.evaluate().isEmpty) {
      await scrollToKey(tester, key, timeout: const Duration(seconds: 20));
      finder = find.byKey(Key(key));
    }
    if (finder.evaluate().isEmpty) continue;
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 150));
    finder = find.byKey(Key(key));
    if (finder.evaluate().isEmpty) continue;
    if (!await _waitHittable(tester, finder)) continue;
    finder = find.byKey(Key(key));
    if (finder.evaluate().isEmpty) continue;
    await tester.tap(finder, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 150));
    return;
  }
  throw TestFailure('key "$key" could not be brought on screen and tapped');
}

/// Enters [text] into the field keyed [key], scrolling it into view first.
Future<void> enterKey(WidgetTester tester, String key, String text) async {
  final Finder finder = find.byKey(Key(key));
  if (finder.evaluate().isEmpty) {
    await scrollToKey(tester, key, timeout: const Duration(seconds: 20));
  }
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.enterText(finder, text);
  await tester.pump(const Duration(milliseconds: 100));
}

/// Enters [text] and submits the keyboard's search action.
Future<void> searchKey(WidgetTester tester, String key, String text) async {
  await enterKey(tester, key, text);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pump(const Duration(milliseconds: 200));
}

/// Drags the active screen's vertical list down until [finder] matches a built
/// widget (returns at once if already built). A lazy `ListView` does not build
/// rows below its cache extent, so an action at the bottom of a long form does
/// not exist in the tree until the list scrolls.
Future<void> scrollUntilFound(
  WidgetTester tester,
  Finder finder, {
  int maxScrolls = 120,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  int scrolls = 0;
  while (DateTime.now().isBefore(deadline)) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 150));
    if (finder.evaluate().isNotEmpty) return;
    // Only the screen's vertical lists: a text field owns its own scrollable
    // and must not be dragged instead of the list.
    final Finder vertical = find.byWidgetPredicate(
      (Widget widget) =>
          widget is Scrollable &&
          (widget.axisDirection == AxisDirection.down || widget.axisDirection == AxisDirection.up),
    );
    final List<Element> scrollables = vertical
        .evaluate()
        .where((Element element) => element.findAncestorWidgetOfExactType<EditableText>() == null)
        .toList();
    if (scrollables.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      continue;
    }
    if (scrolls >= maxScrolls) break;
    await tester.drag(
      find.byElementPredicate((Element e) => e == scrollables.last),
      const Offset(0, -300),
    );
    scrolls++;
    await tester.pump(const Duration(milliseconds: 150));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  if (finder.evaluate().isNotEmpty) return;
  throw TestFailure('widget "$finder" was not found after $scrolls scrolls');
}

/// Scrolls the screen's list until the keyed widget is built.
Future<void> scrollToKey(
  WidgetTester tester,
  String key, {
  int maxScrolls = 120,
  Duration timeout = const Duration(seconds: 30),
}) {
  return scrollUntilFound(tester, find.byKey(Key(key)), maxScrolls: maxScrolls, timeout: timeout);
}

/// Taps the bottom-navigation destination with [icon].
Future<void> openTab(WidgetTester tester, IconData icon) async {
  final Finder target = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byIcon(icon),
  );
  await waitFor(tester, target, description: 'bottom destination $icon');
  await tester.tap(target.last);
  await tester.pump(const Duration(milliseconds: 200));
}

/// Opens a secondary module by its localised tile label on the More screen.
Future<void> openMoreModule(WidgetTester tester, String label) async {
  await openTab(tester, Icons.more_horiz);
  final Finder tile = find.text(label);
  await waitFor(tester, tile, description: 'More tile "$label"');
  await tapFinder(tester, tile.last);
}

/// The app strings of the mounted shell.
AppLocalizations l10nOf(WidgetTester tester) {
  return AppLocalizations.of(tester.element(find.byType(NavigationBar).first));
}

/// Asserts the shell is laid out in the journey's language direction.
void expectLanguageDirection(WidgetTester tester, E2EEnvironment environment) {
  final TextDirection direction = Directionality.of(
    tester.element(find.byType(NavigationBar).first),
  );
  expect(
    direction,
    environment.language == AppLanguage.ar ? TextDirection.rtl : TextDirection.ltr,
    reason: 'the ${environment.language.name} journey must render in its direction',
  );
}

/// One line of journey evidence in the CI log. It never carries an address, a
/// phone number, a code or a token.
void logStep(String role, String message) => debugPrint('[S9.4][$role] $message');

final class _SeededPreferencesStore implements PreferencesStore {
  _SeededPreferencesStore(this._value);

  AppPreferences? _value;

  @override
  Future<AppPreferences?> read() async => _value;

  @override
  Future<void> write(AppPreferences preferences) async {
    _value = preferences;
  }
}

final class _NoDevServerStore implements DevServerStore {
  const _NoDevServerStore();

  @override
  Future<Uri?> read() async => null;

  @override
  Future<void> write(Uri? value) async {}
}

/// A disposable device has no lock-screen credential; the app lock skips
/// itself exactly as design/04 requires when no credential exists.
final class _NoDeviceAuthenticator implements DeviceAuthenticator {
  const _NoDeviceAuthenticator();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<DeviceAuthResult> authenticate({required String reason}) async =>
      DeviceAuthResult.unavailable;
}

final class _MemoryStocktakeDraftStore implements StocktakeDraftStore {
  StocktakeDraftRecord? _record;

  @override
  Future<StocktakeDraftRecord?> read(String userId) async => _record;

  @override
  Future<void> write(String userId, StocktakeDraftRecord record) async {
    _record = record;
  }

  @override
  Future<void> clear(String userId) async {
    _record = null;
  }
}

final class _MemoryAttendanceDraftStore implements AttendanceDraftStore {
  AttendanceDraftRecord? _record;

  @override
  Future<AttendanceDraftRecord?> read(String userId) async => _record;

  @override
  Future<void> write(String userId, AttendanceDraftRecord record) async {
    _record = record;
  }

  @override
  Future<void> clear(String userId) async {
    _record = null;
  }
}
