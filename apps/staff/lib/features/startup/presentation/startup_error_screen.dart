import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';

/// The configuration could not be read, so the app has no origin to talk to.
/// Retrying is the only useful action, and it re-runs the whole sequence.
class StartupErrorScreen extends ConsumerWidget {
  const StartupErrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: BkdErrorState(
          title: l10n.startup_failed_title,
          message: l10n.startup_failed_body,
          onRetry: () => retryBootstrap(ref),
        ),
      ),
    );
  }
}
