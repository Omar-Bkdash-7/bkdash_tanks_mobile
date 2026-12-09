import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../domain/staff_module.dart';

/// The localised label of a registered module.
///
/// The registry stays free of localisation until a widget needs a string; this
/// switch is the one place a module id becomes copy.
String staffModuleLabel(AppLocalizations l10n, StaffModuleId id) => switch (id) {
  StaffModuleId.home => l10n.staff_module_home,
  StaffModuleId.sales => l10n.staff_module_sales,
  StaffModuleId.inventory => l10n.staff_module_inventory,
  StaffModuleId.production => l10n.staff_module_production,
  StaffModuleId.procurement => l10n.staff_module_procurement,
  StaffModuleId.hr => l10n.staff_module_hr,
  StaffModuleId.finance => l10n.staff_module_finance,
  StaffModuleId.admin => l10n.staff_module_admin,
};

/// The localised display name of a role.
String staffRoleLabel(AppLocalizations l10n, Role role) => switch (role) {
  Role.admin => l10n.staff_role_admin,
  Role.staff => l10n.staff_role_staff,
  Role.customer => l10n.staff_role_customer,
};
