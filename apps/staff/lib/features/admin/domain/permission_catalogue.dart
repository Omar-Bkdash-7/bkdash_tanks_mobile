import 'package:bkdash_core/bkdash_core.dart';

/// The permission modules in the order the editor groups them (S9.1).
const List<PermissionModule> permissionModuleOrder = <PermissionModule>[
  PermissionModule.sales,
  PermissionModule.inventory,
  PermissionModule.procurement,
  PermissionModule.production,
  PermissionModule.hr,
  PermissionModule.finance,
  PermissionModule.reports,
  PermissionModule.users,
];

/// The 26 permissions of one module, in catalogue order.
List<Permission> permissionsOfModule(PermissionModule module) => <Permission>[
  for (final permission in Permission.values)
    if (permission.module == module) permission,
];

/// One job-role preset of the permissions editor.
///
/// A preset is convenience only (design/02 rule 4): tapping it replaces the
/// current selection, and every checkbox stays adjustable afterwards. What is
/// sent is always the resulting list, never the preset name.
final class PermissionPreset {
  const PermissionPreset({required this.id, required this.permissions});

  final String id;
  final Set<Permission> permissions;
}

/// The presets offered above the permission groups.
const List<PermissionPreset> permissionPresets = <PermissionPreset>[
  PermissionPreset(
    id: 'salesClerk',
    permissions: <Permission>{
      Permission.salesRead,
      Permission.salesWrite,
      Permission.salesConfirm,
      Permission.salesPay,
    },
  ),
  PermissionPreset(
    id: 'warehouse',
    permissions: <Permission>{
      Permission.inventoryRead,
      Permission.inventoryWrite,
      Permission.inventoryAdjust,
      Permission.procurementRead,
    },
  ),
  PermissionPreset(
    id: 'production',
    permissions: <Permission>{Permission.productionRead, Permission.productionWrite},
  ),
  PermissionPreset(id: 'hr', permissions: <Permission>{Permission.hrRead, Permission.hrWrite}),
  PermissionPreset(
    id: 'accountant',
    permissions: <Permission>{
      Permission.financeRead,
      Permission.financeWrite,
      Permission.procurementRead,
      Permission.procurementPay,
      Permission.reportsRead,
      Permission.costsRead,
    },
  ),
  PermissionPreset(
    id: 'readOnly',
    permissions: <Permission>{
      Permission.salesRead,
      Permission.inventoryRead,
      Permission.procurementRead,
      Permission.productionRead,
      Permission.hrRead,
      Permission.financeRead,
      Permission.reportsRead,
    },
  ),
];
