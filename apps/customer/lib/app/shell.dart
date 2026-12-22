import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/notifications/application/push_permission_controller.dart';
import '../features/notifications/domain/push_permission.dart';
import '../features/orders/application/orders_badge_controller.dart';
import '../features/orders/application/orders_controller.dart';
import '../features/orders/presentation/orders_branch_scope.dart';
import 'bootstrap.dart';
import 'connectivity.dart';
import 'diagnostics.dart';

/// The bottom-nav shell of the signed-in customer: Catalogue · Orders ·
/// Statement · Account.
///
/// [StatefulNavigationShell] keeps each branch's state, so moving to Orders and
/// back does not rebuild the catalogue or lose its scroll position.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  /// The Orders branch's position in the bottom bar.
  static const int ordersBranch = 1;

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// The soft update prompt is shown once per app run (audit 2.9, parity with
  /// the staff shell's S9.2 behaviour).
  bool _updatePrompted = false;

  /// The notification priming explanation is shown once when the OS has not
  /// asked yet and the customer has not already declined it.
  bool _notificationPrompted = false;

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
        // A barrier/back dismissal counts as "Not now": never nag on launch.
        await controller.dismissPrompt();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final StatefulNavigationShell navigationShell = widget.navigationShell;
    final int ordersBadge = ref.watch(ordersBadgeProvider);
    final bool onOrders = navigationShell.currentIndex == AppShell.ordersBranch;
    final bool offline = ref.watch(offlineProvider);
    final PushPermissionState? pushPermission = ref.watch(pushPermissionProvider).value;
    _maybeShowUpdatePrompt();
    _maybeShowNotificationPrompt(pushPermission);
    // C4.3: the Orders screen records what it shows as seen, but only while
    // this branch is the visible one. A plain inherited value keeps that
    // fact out of the provider graph, so the orders list is not pulled
    // before the customer opens the tab.
    final Widget content = OrdersBranchScope(visible: onOrders, child: navigationShell);

    return Scaffold(
      body: offline
          ? Column(
              children: <Widget>[
                const SafeArea(bottom: false, child: BkdOfflineBanner()),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: content,
                  ),
                ),
              ],
            )
          : content,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          // C4.3: the badge promised a change, so opening Orders re-reads the
          // page instead of showing whatever the branch cached last visit. A
          // never-opened branch loads itself; only an existing page is
          // refreshed here, so the first tap makes one request, not two.
          if (index == AppShell.ordersBranch && ref.read(ordersControllerProvider.exists)) {
            unawaited(ref.read(ordersControllerProvider.notifier).refresh());
          }
          navigationShell.goBranch(
            index,
            // Tapping the current tab returns to its first location, the
            // platform convention for a bottom bar.
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: <NavigationDestination>[
          NavigationDestination(
            key: const Key('nav_catalogue'),
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront),
            label: l10n.nav_catalogue,
          ),
          NavigationDestination(
            key: const Key('nav_orders'),
            icon: _OrdersBadge(
              key: const Key('orders_badge'),
              count: ordersBadge,
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: _OrdersBadge(
              key: const Key('orders_badge_selected'),
              count: ordersBadge,
              child: const Icon(Icons.receipt_long),
            ),
            label: l10n.nav_orders,
          ),
          NavigationDestination(
            key: const Key('nav_statement'),
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: l10n.nav_statement,
          ),
          NavigationDestination(
            key: const Key('nav_account'),
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.nav_account,
          ),
        ],
      ),
    );
  }
}

/// The Orders icon with the number of statuses that moved since last seen.
class _OrdersBadge extends StatelessWidget {
  const _OrdersBadge({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text(count > 99 ? '99+' : '$count'),
      child: child,
    );
  }
}
