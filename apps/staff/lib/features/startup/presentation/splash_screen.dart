import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

/// The staff cold-start screen: no configuration or session is known yet, so
/// it shows only the brand, the staff product line and a progress bar, in the
/// palette the device asks for.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BkdSplashScreen(label: l10n.startup_loading, tagline: l10n.staff_splash_tagline);
  }
}
