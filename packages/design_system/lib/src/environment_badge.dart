import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/material.dart';

/// Marks a non-production build so nobody ships a screenshot of `dev` as if it
/// were the real thing.
///
/// It is silent in `prod` and ignores hit testing, so it never blocks a tap.
class EnvironmentBadge extends StatelessWidget {
  const EnvironmentBadge({super.key, required this.environment, required this.child});

  final AppEnvironment environment;
  final Widget child;

  /// The ribbon colour per environment: warning for `dev`, brand violet for
  /// `staging`, teal for `prod` (unused today, kept so the mapping is total).
  static Color colorFor(AppEnvironment environment) => switch (environment) {
    AppEnvironment.dev => const Color(0xFFB45309),
    AppEnvironment.staging => const Color(0xFF6D28D9),
    AppEnvironment.prod => const Color(0xFF0F766E),
  };

  @override
  Widget build(BuildContext context) {
    if (environment.isProduction) return child;
    return Banner(
      message: environment.label,
      location: BannerLocation.topEnd,
      color: colorFor(environment),
      child: child,
    );
  }
}
