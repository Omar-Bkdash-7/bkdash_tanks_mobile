import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
class StaffShell extends ConsumerWidget {
  const StaffShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final Permissions? permissions = ref.watch(permissionsProvider);
    if (permissions == null) {
      // The session ended while this branch was still on screen (sign-out from
      // a screen, the lock fallback): the router is replacing it with login.
      // `NavigationBar` needs at least two destinations, and "More" alone is
      // not one, so the bar cannot be built from a signed-out claim set.
      return navigationShell;
    }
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

    return Scaffold(
      body: navigationShell,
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
