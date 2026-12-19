import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';

import '../../navigation/presentation/module_labels.dart';
import '../domain/admin_rules.dart';
import '../domain/permission_catalogue.dart';
import '../domain/staff_user.dart';

/// The localized display name of an account role.
String adminRoleLabel(AppLocalizations l10n, AdminUserRole role) => staffRoleLabel(l10n, role.role);

String userStatusLabel(AppLocalizations l10n, UserStatus status) => switch (status) {
  UserStatus.pending => l10n.admin_statusPending,
  UserStatus.active => l10n.admin_statusActive,
  UserStatus.suspended => l10n.admin_statusSuspended,
};

BkdTone userStatusTone(UserStatus status) => switch (status) {
  UserStatus.pending => BkdTone.warning,
  UserStatus.active => BkdTone.success,
  UserStatus.suspended => BkdTone.danger,
};

String adminPermissionModuleLabel(AppLocalizations l10n, PermissionModule module) =>
    switch (module) {
      PermissionModule.users => l10n.admin_moduleUsers,
      PermissionModule.inventory => l10n.admin_moduleInventory,
      PermissionModule.procurement => l10n.admin_moduleProcurement,
      PermissionModule.production => l10n.admin_moduleProduction,
      PermissionModule.sales => l10n.admin_moduleSales,
      PermissionModule.hr => l10n.admin_moduleHr,
      PermissionModule.finance => l10n.admin_moduleFinance,
      PermissionModule.reports => l10n.admin_moduleReports,
    };

String adminPermissionLabel(AppLocalizations l10n, Permission permission) => switch (permission) {
  Permission.usersManage => l10n.admin_permUsersManage,
  Permission.inventoryRead => l10n.admin_permInventoryRead,
  Permission.inventoryWrite => l10n.admin_permInventoryWrite,
  Permission.inventoryAdjust => l10n.admin_permInventoryAdjust,
  Permission.procurementRead => l10n.admin_permProcurementRead,
  Permission.procurementWrite => l10n.admin_permProcurementWrite,
  Permission.procurementPay => l10n.admin_permProcurementPay,
  Permission.productionRead => l10n.admin_permProductionRead,
  Permission.productionWrite => l10n.admin_permProductionWrite,
  Permission.salesRead => l10n.admin_permSalesRead,
  Permission.salesWrite => l10n.admin_permSalesWrite,
  Permission.salesConfirm => l10n.admin_permSalesConfirm,
  Permission.salesPay => l10n.admin_permSalesPay,
  Permission.salesVoid => l10n.admin_permSalesVoid,
  Permission.salesOverrideCredit => l10n.admin_permSalesOverrideCredit,
  Permission.salesOverridePrice => l10n.admin_permSalesOverridePrice,
  Permission.hrRead => l10n.admin_permHrRead,
  Permission.hrWrite => l10n.admin_permHrWrite,
  Permission.payrollApprove => l10n.admin_permPayrollApprove,
  Permission.payrollPay => l10n.admin_permPayrollPay,
  Permission.financeRead => l10n.admin_permFinanceRead,
  Permission.financeWrite => l10n.admin_permFinanceWrite,
  Permission.ratesWrite => l10n.admin_permRatesWrite,
  Permission.reportsRead => l10n.admin_permReportsRead,
  Permission.costsRead => l10n.admin_permCostsRead,
  Permission.auditRead => l10n.admin_permAuditRead,
};

String adminPresetLabel(AppLocalizations l10n, PermissionPreset preset) => switch (preset.id) {
  'salesClerk' => l10n.admin_presetSalesClerk,
  'warehouse' => l10n.admin_presetWarehouse,
  'production' => l10n.admin_presetProduction,
  'hr' => l10n.admin_presetHr,
  'accountant' => l10n.admin_presetAccountant,
  _ => l10n.admin_presetReadOnly,
};

/// The localized message for a failed user administration write.
String adminFailureMessage(AppLocalizations l10n, Object failure) {
  if (failure is SelfProtectionFailure) return l10n.admin_errorSelf;
  if (failure is AppFailure) {
    return ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false);
  }
  return l10n.error_unexpected;
}
