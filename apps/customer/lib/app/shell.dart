import 'dart:async';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/orders/application/orders_badge_controller.dart';
import '../features/orders/application/orders_controller.dart';
import '../features/orders/presentation/orders_branch_scope.dart';
import 'connectivity.dart';

/// The bottom-nav shell of the signed-in customer: Catalogue · Orders ·
/// Statement · Account.
///
/// [StatefulNavigationShell] keeps each branch's state, so moving to Orders and
/// back does not rebuild the catalogue or lose its scroll position.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  /// The Orders branch's position in the bottom bar.
  static const int ordersBranch = 1;

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final int ordersBadge = ref.watch(ordersBadgeProvider);
    final bool onOrders = navigationShell.currentIndex == ordersBranch;
    final bool offline = ref.watch(offlineProvider);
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
          if (index == ordersBranch && ref.read(ordersControllerProvider.exists)) {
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
