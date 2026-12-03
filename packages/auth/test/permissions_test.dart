import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('ADMIN holds the whole catalogue without a claim', () {
    const permissions = Permissions(role: Role.admin);

    expect(permissions.can(Permission.salesRead), isTrue);
    expect(permissions.can(Permission.payrollPay), isTrue);
    expect(permissions.all, Permission.values.toSet());
  });

  test('CUSTOMER holds nothing, even when a claim lists something', () {
    final permissions = Permissions(role: Role.customer, granted: {Permission.salesRead});

    // The staff app never shows a customer a button for a claim the role cannot
    // hold: the server refuses it, and the UI would too late.
    expect(permissions.can(Permission.salesRead), isFalse);
  });

  test('STAFF holds only what the server listed', () {
    final permissions = Permissions(role: Role.staff, granted: {Permission.salesRead});

    expect(permissions.can(Permission.salesRead), isTrue);
    expect(permissions.can(Permission.salesVoid), isFalse);
  });

  test('the session is the one place the claims come from', () {
    final session = sessionAt(DateTime.utc(2026, 12, 3, 9, 15));
    final permissions = Permissions.of(session);

    expect(permissions.role, Role.staff);
    expect(permissions.can(Permission.salesRead), isTrue);
    expect(permissions.can(Permission.hrWrite), isFalse);
  });

  test('canAny and canAll answer the two route questions', () {
    final permissions = Permissions(role: Role.staff, granted: {Permission.salesRead});

    expect(permissions.canAny({Permission.salesVoid, Permission.salesRead}), isTrue);
    expect(permissions.canAll({Permission.salesVoid, Permission.salesRead}), isFalse);
    expect(permissions.canAll({Permission.salesRead}), isTrue);
  });
}
