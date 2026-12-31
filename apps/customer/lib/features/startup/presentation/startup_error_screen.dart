import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../app/providers.dart';
import 'dev_server_panel.dart';

/// The configuration could not be read, so the app has no origin to talk to.
/// Retrying is the only useful action, and it re-runs the whole sequence.
///
/// A development build gets one more action: the compiled origin rarely works
/// on a physical phone, so the panel below the retry lets a developer point
/// this install at the backend's address on the LAN.
class StartupErrorScreen extends ConsumerWidget {
  const StartupErrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDev = ref.watch(appConfigProvider).environment == AppEnvironment.dev;
    // A failed bootstrap may drop a stale saved address and move the effective
    // origin back to the compiled one; keying the panel recreates its field
    // with that recovered origin instead of showing the discarded address.
    final String origin = ref.watch(effectiveAppConfigProvider).apiBaseUrl.toString();
    return Scaffold(
      body: SafeArea(
        child: BkdErrorState(
          title: l10n.startup_failed_title,
          message: l10n.startup_failed_body,
          onRetry: () => retryBootstrap(ref),
          footer: isDev ? DevServerPanel(key: ValueKey<String>(origin)) : null,
        ),
      ),
    );
  }
}
