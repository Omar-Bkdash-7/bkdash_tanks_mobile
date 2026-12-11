import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter/material.dart';

import '../../../app/routes.dart';

/// The seven staff modules of design/02 plus the always-visible home.
///
/// The registry is the one place a module declares its route, icon and the
/// permissions that make it visible. Navigation and the home cards are built
/// from it, so a module cannot appear in one surface and vanish from another.
enum StaffModuleId { home, sales, inventory, production, procurement, hr, finance, admin }

/// One entry of the staff module registry.
final class StaffModule {
  const StaffModule({
    required this.id,
    required this.route,
    required this.icon,
    required this.requiresAny,
    required this.primary,
  });

  final StaffModuleId id;

  /// The module root; nested routes live under it.
  final String route;

  /// The outline icon used in the bottom bar and the home cards.
  final IconData icon;

  /// The permissions that make the module visible. Empty means every
  /// signed-in staff account sees it (Home).
  final Set<Permission> requiresAny;

  /// Whether the module belongs in the bottom bar when visible. The rest live
  /// under More.
  final bool primary;
}

/// The registry, in display order.
const List<StaffModule> staffModules = <StaffModule>[
  StaffModule(
    id: StaffModuleId.home,
    route: AppRoutes.home,
    icon: Icons.dashboard_outlined,
    requiresAny: <Permission>{},
    primary: true,
  ),
  StaffModule(
    id: StaffModuleId.sales,
    route: AppRoutes.sales,
    icon: Icons.point_of_sale_outlined,
    requiresAny: <Permission>{Permission.salesRead},
    primary: true,
  ),
  StaffModule(
    id: StaffModuleId.inventory,
    route: AppRoutes.inventory,
    icon: Icons.inventory_2_outlined,
    requiresAny: <Permission>{Permission.inventoryRead},
    primary: true,
  ),
  StaffModule(
    id: StaffModuleId.production,
    route: AppRoutes.production,
    icon: Icons.precision_manufacturing_outlined,
    requiresAny: <Permission>{Permission.productionRead},
    primary: true,
  ),
  StaffModule(
    id: StaffModuleId.procurement,
    route: AppRoutes.procurement,
    icon: Icons.local_shipping_outlined,
    requiresAny: <Permission>{Permission.procurementRead},
    primary: false,
  ),
  StaffModule(
    id: StaffModuleId.hr,
    route: AppRoutes.hr,
    icon: Icons.badge_outlined,
    requiresAny: <Permission>{Permission.hrRead},
    primary: false,
  ),
  StaffModule(
    id: StaffModuleId.finance,
    route: AppRoutes.finance,
    icon: Icons.account_balance_outlined,
    requiresAny: <Permission>{Permission.financeRead, Permission.reportsRead},
    primary: false,
  ),
  StaffModule(
    id: StaffModuleId.admin,
    route: AppRoutes.admin,
    icon: Icons.admin_panel_settings_outlined,
    requiresAny: <Permission>{Permission.usersManage},
    primary: false,
  ),
];

/// The modules [permissions] may see, in registry order.
///
/// A module with no visible permission is absent, not disabled: a greyed-out
/// Sales tab tells a warehouse user about a world they cannot enter.
List<StaffModule> visibleModules(Permissions? permissions) {
  if (permissions == null) return const <StaffModule>[];
  return <StaffModule>[
    for (final module in staffModules)
      if (module.requiresAny.isEmpty || permissions.canAny(module.requiresAny)) module,
  ];
}

/// The modules the bottom bar shows before More.
List<StaffModule> primaryModules(Permissions? permissions) =>
    visibleModules(permissions).where((module) => module.primary).toList(growable: false);

/// The modules listed on the More screen.
List<StaffModule> moreModules(Permissions? permissions) =>
    visibleModules(permissions).where((module) => !module.primary).toList(growable: false);

/// The module [route] belongs to, or null for the shell's own More and
/// Settings pages.
///
/// Nested routes inherit their module (`/sales/orders/:id` is Sales), so a deep
/// link to a detail screen is gated and labelled like its list.
StaffModule? moduleForRoute(String route) {
  final String path = Uri.tryParse(route)?.path ?? route;
  for (final module in staffModules) {
    if (path == module.route || path.startsWith('${module.route}/')) return module;
  }
  return null;
}

/// The permissions [route] requires, or null when it requires none.
Set<Permission>? requiredPermissionsFor(String route) {
  final module = moduleForRoute(route);
  if (module == null || module.requiresAny.isEmpty) return null;
  return module.requiresAny;
}
