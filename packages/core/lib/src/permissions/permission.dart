/// The permission modules the backend groups its catalogue by
/// (`docs/design/04-auth.md`).
enum PermissionModule { users, inventory, procurement, production, sales, hr, finance, reports }

/// One entry of the backend's permission catalogue.
///
/// The 26 values and their wire names are a copy of
/// `libs/common/src/permissions.ts` in the backend; the test
/// `permission_catalogue_test.dart` compares this enum with the committed
/// snapshot `test/fixtures/backend-permissions.json`, so a permission added on
/// the server fails the app's build instead of arriving as an unknown string in
/// a token.
enum Permission {
  usersManage('users:manage', PermissionModule.users),

  inventoryRead('inventory:read', PermissionModule.inventory),
  inventoryWrite('inventory:write', PermissionModule.inventory),
  inventoryAdjust('inventory:adjust', PermissionModule.inventory),

  procurementRead('procurement:read', PermissionModule.procurement),
  procurementWrite('procurement:write', PermissionModule.procurement),
  procurementPay('procurement:pay', PermissionModule.procurement),

  productionRead('production:read', PermissionModule.production),
  productionWrite('production:write', PermissionModule.production),

  salesRead('sales:read', PermissionModule.sales),
  salesWrite('sales:write', PermissionModule.sales),
  salesConfirm('sales:confirm', PermissionModule.sales),
  salesPay('sales:pay', PermissionModule.sales),
  salesVoid('sales:void', PermissionModule.sales),
  salesOverrideCredit('sales:override-credit', PermissionModule.sales),
  salesOverridePrice('sales:override-price', PermissionModule.sales),

  hrRead('hr:read', PermissionModule.hr),
  hrWrite('hr:write', PermissionModule.hr),
  payrollApprove('payroll:approve', PermissionModule.hr),
  payrollPay('payroll:pay', PermissionModule.hr),

  financeRead('finance:read', PermissionModule.finance),
  financeWrite('finance:write', PermissionModule.finance),
  ratesWrite('rates:write', PermissionModule.finance),

  reportsRead('reports:read', PermissionModule.reports),
  costsRead('costs:read', PermissionModule.reports),
  auditRead('audit:read', PermissionModule.reports);

  const Permission(this.wireName, this.module);

  /// Exactly what the JWT claim and the `user_permissions` column hold.
  final String wireName;

  final PermissionModule module;

  /// The permission with this wire name, or `null` — used when reading a token
  /// that may come from a newer server.
  static Permission? tryParse(String value) {
    for (final permission in Permission.values) {
      if (permission.wireName == value) return permission;
    }
    return null;
  }

  /// Like [tryParse] but throws, for the places that must never guess.
  static Permission parse(String value) {
    final permission = tryParse(value);
    if (permission == null) {
      throw ArgumentError.value(value, 'permission', 'is not in the catalogue');
    }
    return permission;
  }

  /// Parses a claim, ignoring what this build does not know: the server may
  /// ship a new permission before the app is updated, and that must not break
  /// an existing session.
  static Set<Permission> parseAll(Iterable<String> values) => {
    for (final value in values) ?tryParse(value),
  };

  @override
  String toString() => wireName;
}
