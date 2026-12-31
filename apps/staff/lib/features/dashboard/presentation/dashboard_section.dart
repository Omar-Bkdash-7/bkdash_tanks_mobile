import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../application/dashboard_controller.dart';
import '../domain/dashboard_snapshot.dart';
import 'dashboard_cards.dart';
import 'dashboard_states.dart';

/// The five live figures of design 07 (`GET /v1/dashboard`).
///
/// A card whose service is down says so and offers a retry; the other four keep
/// their numbers. The section is absent without `reports:read`, and the reason
/// is stated once instead of leaving an unexplained gap.
class DashboardSection extends ConsumerWidget {
  const DashboardSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Permissions? permissions = ref.watch(permissionsProvider);
    if (permissions == null || !permissions.can(Permission.reportsRead)) {
      return const _Forbidden();
    }

    final AsyncValue<DashboardSnapshot> dashboard = ref.watch(dashboardProvider);
    final String phase = dashboard.hasValue
        ? 'data'
        : dashboard.hasError
        ? 'error'
        : 'loading';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Header(asOf: dashboard.hasValue ? dashboard.requireValue.generatedAt : null),
        const SizedBox(height: BkdSpacing.sm),
        BkdFadeSlideIn(
          key: ValueKey<String>(phase),
          duration: BkdMotion.normal,
          rise: 8,
          child: switch (dashboard) {
            AsyncValue<DashboardSnapshot>(:final DashboardSnapshot value?) => DashboardCards(
              snapshot: value,
            ),
            AsyncValue<DashboardSnapshot>(error: final Object error?) => DashboardFailure(
              error: error,
            ),
            _ => const DashboardSkeleton(),
          },
        ),
      ],
    );
  }
}

/// The title, with the moment the figures were made when they are known.
final class _Header extends StatelessWidget {
  const _Header({required this.asOf});

  /// The fetch time; null while loading and after a failure.
  final DateTime? asOf;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final DateTime? moment = asOf;
    return Row(
      children: <Widget>[
        Expanded(child: Text(l10n.dashboard_title, style: theme.textTheme.titleMedium)),
        if (moment != null)
          Flexible(
            child: Text(
              l10n.dashboard_asOf(DateFormatter().dateTime(moment.toLocal())),
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

/// The reason the section is absent, stated once instead of an empty gap.
final class _Forbidden extends StatelessWidget {
  const _Forbidden();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return BkdCard(
      child: Text(
        l10n.dashboard_forbidden,
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
