import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bootstrap.dart';
import '../../../app/connectivity.dart';
import '../../../app/diagnostics.dart';
import '../../notifications/application/push_permission_controller.dart';
import '../../notifications/domain/push_permission.dart';
import '../../pending/application/pending_submissions_controller.dart';
import '../../permissions/application/permissions_controller.dart';
import '../domain/staff_module.dart';
import 'module_labels.dart';

/// The permission-driven bottom bar of the signed-in staff app.
///
/// The shell route still defines every branch; this widget only offers the
/// ones the claims make visible. The branch index is not the destination
/// index — a warehouse account has Home and More where an administrator has
/// five tabs — so the two are mapped explicitly.
class StaffShell extends ConsumerStatefulWidget {
  const StaffShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends ConsumerState<StaffShell> {
  /// The soft update prompt is shown once per app run (S9.2).
  bool _updatePrompted = false;

  /// The notification priming explanation is shown once when the OS has not
  /// asked yet and the user has not already declined it.
  bool _notificationPrompted = false;

  /// The branch index each primary module owns in the router.
  static const Map<StaffModuleId, int> _branchOf = <StaffModuleId, int>{
    StaffModuleId.home: 0,
    StaffModuleId.sales: 1,
    StaffModuleId.inventory: 2,
    StaffModuleId.production: 3,
  };

  /// The More branch is always last and always offered: it holds Settings and
  /// sign-out even for an account with no secondary module.
  static const int _moreBranch = 4;

  /// The soft update gate of S9.2: a newer build exists but this one still
  /// works, so the user is told once and can continue.
  void _maybeShowUpdatePrompt() {
    if (_updatePrompted) return;
    final Bootstrap? data = ref.read(bootstrapProvider).value;
    if (data == null || data.update != UpdateRequirement.soft) return;
    _updatePrompted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final String latest = data.systemConfig.latestAppVersion ?? '—';
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          key: const Key('update_soft_prompt'),
          title: Text(l10n.update_soft_title),
          content: Text(l10n.update_soft_body(latest, appVersion)),
          actions: <Widget>[
            TextButton(
              key: const Key('update_soft_later'),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.update_soft_later),
            ),
          ],
        ),
      );
    });
  }

  /// The notification permission priming prompt (audit 2.9): the explanation
  /// comes before the OS dialog, and "Not now" is remembered.
  void _maybeShowNotificationPrompt(PushPermissionState? permission) {
    if (_notificationPrompted || permission == null || !permission.shouldPrompt) return;
    _notificationPrompted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final bool? allow = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          key: const Key('notifications_permission_prompt'),
          title: Text(l10n.notifications_permission_title),
          content: Text(l10n.notifications_permission_body),
          actions: <Widget>[
            TextButton(
              key: const Key('notifications_permission_not_now'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.notifications_permission_not_now),
            ),
            FilledButton(
              key: const Key('notifications_permission_allow'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.notifications_permission_allow),
            ),
          ],
        ),
      );
      if (!mounted) return;
      final PushPermissionController controller = ref.read(pushPermissionProvider.notifier);
      if (allow == true) {
        await controller.request();
      } else {
        await controller.dismissPrompt();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final StatefulNavigationShell navigationShell = widget.navigationShell;
    final PushPermissionState? pushPermission = ref.watch(pushPermissionProvider).value;
    final Permissions? permissions = ref.watch(permissionsProvider);
    if (permissions == null) {
      // The session ended while this branch was still on screen (sign-out from
      // a screen, the lock fallback): the router is replacing it with login.
      // `NavigationBar` needs at least two destinations, and "More" alone is
      // not one, so the bar cannot be built from a signed-out claim set.
      return navigationShell;
    }
    _maybeShowUpdatePrompt();
    _maybeShowNotificationPrompt(pushPermission);
    final List<StaffModule> primary = primaryModules(permissions);
    final int unresolved = ref
        .watch(pendingSubmissionsProvider)
        .where((submission) => !submission.verified)
        .length;

    final List<int> branches = <int>[
      for (final module in primary) _branchOf[module.id]!,
      _moreBranch,
    ];
    final int selected = branches.indexOf(navigationShell.currentIndex);
    final bool offline = ref.watch(offlineProvider);

    return Scaffold(
      body: offline
          ? Column(
              children: <Widget>[
                const SafeArea(bottom: false, child: BkdOfflineBanner()),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: navigationShell,
                  ),
                ),
              ],
            )
          : navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? branches.length - 1 : selected,
        onDestinationSelected: (index) {
          final int branch = branches[index];
          navigationShell.goBranch(
            branch,
            // Tapping the current tab returns to its first location, the
            // platform convention for a bottom bar.
            initialLocation: branch == navigationShell.currentIndex,
          );
        },
        destinations: <NavigationDestination>[
          for (final module in primary)
            NavigationDestination(
              icon: Icon(module.icon),
              selectedIcon: Icon(module.icon),
              label: staffModuleLabel(l10n, module.id),
            ),
          NavigationDestination(
            icon: _MoreIcon(count: unresolved),
            selectedIcon: _MoreIcon(count: unresolved),
            label: l10n.staff_module_more,
          ),
        ],
      ),
    );
  }
}

/// The More icon with the unresolved-submission count.
///
/// The count is unverified postings only: a checked, discardable record is no
/// longer unresolved.
class _MoreIcon extends StatelessWidget {
  const _MoreIcon({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text(count > 99 ? '99+' : '$count'),
      child: const Icon(Icons.more_horiz),
    );
  }
}
