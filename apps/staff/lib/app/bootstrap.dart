import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/pending/application/pending_submissions_controller.dart';
import '../features/permissions/application/permissions_controller.dart';
import '../features/preferences/application/preferences_controller.dart';
import 'dev_server.dart';
import 'diagnostics.dart';
import 'providers.dart';

/// What a started app knows before it chooses a screen.
final class Bootstrap {
  const Bootstrap({required this.systemConfig, required this.update});

  /// The deployment's configuration: OTP limits and the optional update
  /// fields.
  final SystemConfig systemConfig;

  /// What this build must do about its own version.
  final UpdateRequirement update;
}

/// The deployment configuration for this session (cached by the client).
final systemConfigProvider = FutureProvider<SystemConfig>((ref) {
  return ref.watch(systemConfigClientProvider).load();
});

/// The bootstrap sequence of design/02: read the device preferences, load
/// config → min-version gate → restore session → refresh permissions from
/// `GET /auth/me`.
///
/// The preferences load first and locally: the first-run screen and the login
/// form must already be in the right language even when the config read fails.
/// The session is not restored below a hard floor: there is no screen the user
/// could reach, so rotating a token would only spend a refresh for nothing.
///
/// The permission read is best effort. A token already carries the permissions
/// the server issued it with; `/auth/me` is how a change made while the app was
/// closed reaches the device before the first screen renders. A network failure
/// keeps the token's claims and is retried on resume or after a 403.
final bootstrapProvider = FutureProvider<Bootstrap>((ref) async {
  // The local reads start together and overlap the config fetch (audit 2.2).
  final preferences = ref.read(preferencesProvider.notifier).load();
  // Same reasoning as the preferences: local, and the More badge must already
  // be right on the first frame after the splash.
  final pending = ref.read(pendingSubmissionsProvider.notifier).load();

  // A dev build may have a saved server address from a previous failure. Load
  // it before the first config read, so a stale compiled origin never costs a
  // timeout; every other environment ignores the stored value.
  final environment = ref.read(appConfigProvider).environment;
  await ref.read(devServerOverrideProvider.notifier).load(environment);

  final configFuture = ref.watch(systemConfigProvider.future);
  await Future.wait(<Future<void>>[preferences, pending]);
  final config = await configFuture;

  final current = AppVersion.tryParse(appVersion);
  final requirement = current == null
      ? UpdateRequirement.none
      : UpdatePolicy.fromConfig(
          minAppVersion: config.minAppVersion,
          latestAppVersion: config.latestAppVersion,
        ).evaluate(current);

  if (requirement != UpdateRequirement.hard) {
    await ref.read(sessionControllerProvider).restore();
    final Session? session = ref.read(sessionControllerProvider).session;
    if (session != null && session.role.usesStaffApp) {
      await ref.read(permissionsProvider.notifier).refresh();
    }
  }

  return Bootstrap(systemConfig: config, update: requirement);
});

/// Re-runs the bootstrap after a failure or a retry from the update gate.
void retryBootstrap(WidgetRef ref) {
  ref.invalidate(systemConfigProvider);
  ref.invalidate(bootstrapProvider);
}
