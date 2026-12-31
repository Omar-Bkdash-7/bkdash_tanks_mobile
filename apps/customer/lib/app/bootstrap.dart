import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/preferences/application/preferences_controller.dart';
import 'dev_server.dart';
import 'diagnostics.dart';
import 'providers.dart';

/// What a started app knows before it chooses a screen.
final class Bootstrap {
  const Bootstrap({required this.systemConfig, required this.update});

  /// The deployment's configuration: currencies, decimals, OTP cooldown and the
  /// optional update fields.
  final SystemConfig systemConfig;

  /// What this build must do about its own version.
  final UpdateRequirement update;
}

/// Riverpod 3 retries failed providers by default with backoff. The bootstrap
/// must fail once and show the startup error screen; hidden retries would keep
/// the splash spinning and repeat the request behind the user's back.
Duration? _noAutoRetry(int retryCount, Object error) => null;

/// The deployment configuration for this session (cached by the client).
final systemConfigProvider = FutureProvider<SystemConfig>(
  (ref) => ref.watch(systemConfigClientProvider).load(),
  retry: _noAutoRetry,
);

/// The bootstrap sequence of design/02: read the device preferences, load
/// config → min-version gate → restore session.
///
/// The preferences load first and locally: the startup screens and the
/// language chooser must already be in the right language even when the config
/// read fails. The session is not restored below a hard floor: there is no
/// screen the user could reach, so rotating a token would only spend a refresh
/// for nothing.
final bootstrapProvider = FutureProvider<Bootstrap>((ref) async {
  // Preferences are local and independent of the network: start them now so
  // they finish while the dev override and the config read run (audit 2.2).
  final preferences = ref.read(preferencesProvider.notifier).load();

  // A dev build may have a saved server address from a previous failure. Load
  // it before the first config read, so a stale compiled origin never costs a
  // timeout; every other environment ignores the stored value.
  final compiledConfig = ref.read(appConfigProvider);
  final environment = compiledConfig.environment;
  final devServer = ref.read(devServerOverrideProvider.notifier);
  final bool restoredOverride = await devServer.load(environment);

  final Uri? override = ref.read(devServerOverrideProvider);
  final bool hasStaleOverride =
      environment == AppEnvironment.dev &&
      restoredOverride &&
      override != null &&
      override != compiledConfig.apiBaseUrl;

  final configFuture = ref.watch(systemConfigProvider.future);
  await preferences;
  late SystemConfig config;
  if (!hasStaleOverride) {
    config = await configFuture;
  } else {
    try {
      config = await configFuture;
    } on Object {
      // The saved dev address is unreachable and differs from the compiled
      // one. Drop it and try the compiled origin once, so a rebuild with a new
      // config is never trapped behind an old saved server address.
      await ref.read(devServerOverrideProvider.notifier).clear();
      ref.invalidate(systemConfigProvider);
      config = await ref.read(systemConfigProvider.future);
    }
  }

  final current = AppVersion.tryParse(appVersion);
  final requirement = current == null
      ? UpdateRequirement.none
      : UpdatePolicy.fromConfig(
          minAppVersion: config.minAppVersion,
          latestAppVersion: config.latestAppVersion,
        ).evaluate(current);

  if (requirement != UpdateRequirement.hard) {
    await ref.read(sessionControllerProvider).restore();
  }

  return Bootstrap(systemConfig: config, update: requirement);
}, retry: _noAutoRetry);

/// Re-runs the bootstrap after a failure or a retry from the update gate.
void retryBootstrap(WidgetRef ref) {
  ref.invalidate(systemConfigProvider);
  ref.invalidate(bootstrapProvider);
}
