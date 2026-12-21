import 'dart:convert';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_staff/app/app.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/app/connectivity.dart';
import 'package:bkdash_staff/app/dev_server.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/app_lock/application/app_lock_controller.dart';
import 'package:bkdash_staff/features/app_lock/data/device_authenticator.dart';
import 'package:bkdash_staff/features/pending/data/pending_submission_store.dart';
import 'package:bkdash_staff/features/preferences/data/preferences_store.dart';
import 'package:bkdash_staff/features/preferences/domain/app_preferences.dart';
import 'package:bkdash_testing/bkdash_testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'memory_dev_server_store.dart';

/// A compiled staff configuration for a test scope.
AppConfig staffConfig([String environment = 'dev']) =>
    AppConfig.fromDefines(rawEnvironment: environment, rawApiBaseUrl: 'https://api.bkdash.example');

/// A `GET /v1/config` body the staff bootstrap accepts.
SystemConfig staffTestConfig({
  String? minAppVersion,
  String? latestAppVersion,
  String baseCurrency = 'SYP',
  String secondaryCurrency = 'USD',
}) {
  return SystemConfig.fromJson(<String, Object?>{
    'apiVersion': 'v1',
    'contractVersion': '9.9.9',
    'baseCurrency': baseCurrency,
    'secondaryCurrency': secondaryCurrency,
    'currencies': <String>[baseCurrency, secondaryCurrency],
    'factoryTimezone': 'Asia/Damascus',
    'money': <String, Object?>{'amountDecimals': 2, 'priceDecimals': 2, 'quantityDecimals': 3},
    'pagination': <String, Object?>{'defaultLimit': 20, 'maxLimit': 100},
    'auth': <String, Object?>{'accessTokenTtlSeconds': 900, 'otpResendIntervalSeconds': 60},
    'orderStates': <String, Object?>{
      'draft': <String, Object?>{
        'customer': <String>['confirm', 'cancel'],
        'staff': <String>['confirm'],
      },
    },
    'minAppVersion': ?minAppVersion,
    'latestAppVersion': ?latestAppVersion,
  });
}

/// A JWT whose payload is [claims]; the app never verifies the signature.
String staffJwt(Map<String, Object?> claims) {
  final String header = base64Url.encode(utf8.encode('{"alg":"RS256","kid":"test"}'));
  final String payload = base64Url.encode(utf8.encode(jsonEncode(claims)));
  return '${header.replaceAll('=', '')}.${payload.replaceAll('=', '')}.c2lnbmF0dXJl';
}

const String staffTestUserId = 'staff-user-1';

Map<String, Object?> staffClaims({
  Role role = Role.staff,
  List<String> permissions = const <String>['sales:read', 'inventory:read'],
  String userId = staffTestUserId,
  String sid = 'sid-1',
}) => <String, Object?>{
  'sub': userId,
  'role': role.wireName,
  'permissions': permissions,
  'sid': sid,
};

TokenPair staffTokenPair({
  Role role = Role.staff,
  List<String> permissions = const <String>['sales:read', 'inventory:read'],
  DateTime? accessExpiresAt,
}) {
  return TokenPair(
    accessToken: staffJwt(staffClaims(role: role, permissions: permissions)),
    refreshToken: 'refresh-1',
    accessExpiresAt: accessExpiresAt ?? DateTime.utc(2030),
  );
}

/// A signed-in session with the given role and claimed permissions.
Session staffSession({
  Role role = Role.staff,
  List<String> permissions = const <String>['sales:read', 'inventory:read'],
}) {
  final TokenPair tokens = staffTokenPair(role: role, permissions: permissions);
  return Session(claims: TokenClaims.fromAccessToken(tokens.accessToken), tokens: tokens);
}

/// The auth stack a staff widget test drives: the real module over an in-memory
/// keystore and a mock transport, so restore, `/auth/me`, sign-out and OTP run
/// through the same code production does.
AuthModule staffAuthModule({
  Session? session,
  AppEnvironment environment = AppEnvironment.dev,
  DioResponder? responder,
  SessionStore? store,
  Clock? clock,
  BkdashLogger? logger,
}) {
  final Map<String, String>? values = session == null || store != null
      ? null
      : <String, String>{SecureSessionStore.keyFor(environment): jsonEncode(session.toJson())};
  return AuthModule(
    baseUrl: Uri.parse('https://api.bkdash.example'),
    logger: logger ?? const NoopLogger(),
    store:
        store ??
        SecureSessionStore(storage: InMemorySecureStorage(values), environment: environment),
    clock: clock ?? FixedClock(DateTime.utc(2026, 1, 1)),
    adapter: MockDioAdapter(responder ?? StaffBackend(session: session).responder),
  );
}

/// What the staff auth routes answer for one test.
///
/// The session's claims are the default `/auth/me` answer; a test sets
/// [mePermissions] to prove a permission change reaches the UI. Any other path
/// answers 404, so a screen that calls a route the test did not set up fails
/// loudly.
final class StaffBackend {
  StaffBackend({Session? session, List<String>? mePermissions, Role? meRole, this.meStatus = 200})
    : mePermissions = mePermissions ?? session?.permissions.map((p) => p.wireName).toList(),
      _role = meRole ?? session?.role;

  /// The permissions the next `/auth/me` answers; a test changes it to model a
  /// grant or a revocation.
  List<String>? mePermissions;

  final Role? _role;
  int meStatus;
  int meCalls = 0;

  /// The last address and code the fake OTP routes received.
  String? lastOtpEmail;
  String? lastOtpCode;

  /// The permissions a successful code carries. Defaults to [mePermissions]
  /// with the sales/inventory starter set.
  List<String>? otpPermissions;

  DioResponder get responder => (request) async {
    switch (request.path) {
      case '/v1/auth/otp/request':
        lastOtpEmail = _bodyString(request, 'email');
        return jsonResponse(<String, Object?>{'ok': true}, statusCode: 202);
      case '/v1/auth/otp/verify':
        lastOtpEmail = _bodyString(request, 'email');
        lastOtpCode = _bodyString(request, 'code');
        final List<String> permissions =
            otpPermissions ?? mePermissions ?? const <String>['sales:read', 'inventory:read'];
        return jsonResponse(<String, Object?>{
          'accessToken': staffJwt(staffClaims(role: _role ?? Role.staff, permissions: permissions)),
          'refreshToken': 'refresh-1',
          'tokenType': 'Bearer',
          'expiresInSeconds': 900,
        });
      case '/v1/auth/me':
        meCalls++;
        if (meStatus != 200) {
          return jsonResponse(<String, Object?>{
            'code': 'internal_error',
            'message': 'the server failed',
          }, statusCode: meStatus);
        }
        return jsonResponse(<String, Object?>{
          'sub': staffTestUserId,
          'role': (_role ?? Role.staff).wireName,
          'permissions': mePermissions ?? const <String>[],
          'sid': 'sid-1',
        });
      case '/v1/auth/logout':
        return jsonResponse(<String, Object?>{}, statusCode: 204);
      default:
        return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
    }
  };
}

String? _bodyString(RequestOptions request, String key) {
  final Object? data = request.data;
  if (data is! String) return null;
  final Object? decoded = jsonDecode(data);
  if (decoded is! Map<String, Object?>) return null;
  return decoded[key] as String?;
}

/// Mounts the real staff app with the compiled configuration, a fake
/// `/v1/config` and an auth stack over an in-memory keystore.
///
/// [session] is the session the keystore already held: pass one for a signed-in
/// test, leave it null for the onboarding and login flows. [storedPreferences]
/// defaults to an English record that has completed onboarding, so a test that
/// cares about the first run passes null explicitly.
Future<AuthModule> pumpStaff(
  WidgetTester tester, {
  AppConfig? config,
  SystemConfig? systemConfig,
  Session? session,
  AppPreferences? storedPreferences = const AppPreferences.chosen(language: AppLanguage.en),
  List<BkdPendingSubmission> storedPending = const <BkdPendingSubmission>[],
  bool failConfig = false,
  Future<SystemConfig> Function()? systemConfigLoader,
  StaffBackend? backend,
  SessionStore? sessionStore,
  DevServerStore? devServerStore,
  DioResponder? responder,
  BkdashLogger? logger,
  Clock? clock,
  DeviceAuthenticator? authenticator,
  List<Override> overrides = const <Override>[],
  bool offline = false,
}) async {
  final AppConfig appConfig = config ?? staffConfig();
  final AuthModule module = staffAuthModule(
    session: session,
    environment: appConfig.environment,
    responder: responder ?? (backend ?? StaffBackend(session: session)).responder,
    store: sessionStore,
    logger: logger,
    clock: clock,
  );
  addTearDown(module.dispose);

  SharedPreferences.setMockInitialValues(<String, Object>{
    if (storedPreferences != null)
      SharedPreferencesStore.key: jsonEncode(storedPreferences.toJson()),
    if (storedPending.isNotEmpty)
      SharedPreferencesPendingSubmissionStore.key: jsonEncode(<Map<String, Object?>>[
        for (final submission in storedPending) submission.toJson(),
      ]),
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        ...staffAppOverrides(appConfig),
        authStackProvider.overrideWithValue(module),
        systemConfigProvider.overrideWith((ref) async {
          if (systemConfigLoader != null) return systemConfigLoader();
          if (failConfig) throw const NetworkFailure(message: 'offline');
          return systemConfig ?? staffTestConfig();
        }),
        devServerStoreProvider.overrideWithValue(devServerStore ?? MemoryDevServerStore()),
        if (clock != null) clockProvider.overrideWithValue(clock),
        // A widget test never owns a real device credential. The default is a
        // phone without one, so the lock cannot cover the shell; a lock test
        // passes its own fake and the real prompt flow still runs.
        deviceAuthenticatorProvider.overrideWithValue(
          authenticator ?? const _NoDeviceAuthenticator(),
        ),
        offlineProvider.overrideWithValue(offline),
        ...overrides,
      ],
      child: const BkdashStaffApp(),
    ),
  );
  await tester.pumpAndSettle();
  return module;
}

/// The default test device: no secure lock screen, so the app lock is skipped
/// exactly as design 04 requires on a phone that cannot open it.
final class _NoDeviceAuthenticator implements DeviceAuthenticator {
  const _NoDeviceAuthenticator();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<DeviceAuthResult> authenticate({required String reason}) async {
    return DeviceAuthResult.unavailable;
  }
}
