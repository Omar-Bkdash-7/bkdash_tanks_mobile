import 'dart:convert';
import 'dart:io';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:test/test.dart';

void main() {
  group('Permission catalogue', () {
    final fixture = jsonDecode(
      File('test/fixtures/backend-permissions.json').readAsStringSync(),
    ) as Map<String, Object?>;

    test('has the 26 permissions of the backend', () {
      expect(Permission.values, hasLength(26));
    });

    test('matches the backend catalogue exactly, both directions', () {
      final fromBackend = (fixture['permissions']! as List<Object?>).cast<String>().toSet();
      final fromApp = Permission.values.map((permission) => permission.wireName).toSet();

      expect(
        fromApp.difference(fromBackend),
        isEmpty,
        reason: 'the app knows a permission the backend does not',
      );
      expect(
        fromBackend.difference(fromApp),
        isEmpty,
        reason: 'the backend added a permission; regenerate the fixture and the enum',
      );
      expect(fromApp, hasLength(26));
    });

    test('groups each permission under the backend module', () {
      final modules = fixture['modules']! as Map<String, Object?>;

      for (final entry in modules.entries) {
        final expected = (entry.value! as List<Object?>).cast<String>().toSet();
        final actual = {
          for (final permission in Permission.values)
            if (permission.module.name == entry.key) permission.wireName,
        };
        expect(actual, expected, reason: 'module ${entry.key}');
      }
      expect(modules.keys.toSet(), PermissionModule.values.map((m) => m.name).toSet());
    });

    test('parses a wire name and refuses an unknown one', () {
      expect(Permission.parse('sales:override-credit'), Permission.salesOverrideCredit);
      expect(Permission.tryParse('sales:override-credit'), Permission.salesOverrideCredit);
      expect(Permission.tryParse('sales:teleport'), isNull);
      expect(Permission.tryParse(''), isNull);
      expect(() => Permission.parse('sales:teleport'), throwsArgumentError);
    });

    test('parses a claim while ignoring what this build does not know yet', () {
      final parsed = Permission.parseAll(['sales:read', 'sales:teleport', 'users:manage']);

      expect(parsed, {Permission.salesRead, Permission.usersManage});
      expect(Permission.parseAll(const []), isEmpty);
    });

    test('prints the wire name, which is what a log should show', () {
      expect(Permission.salesVoid.toString(), 'sales:void');
      expect('${Permission.inventoryAdjust}', 'inventory:adjust');
    });
  });

  group('Role', () {
    test('parses the claim case-insensitively and refuses anything else', () {
      expect(Role.parse('ADMIN'), Role.admin);
      expect(Role.parse(' staff '), Role.staff);
      expect(Role.parse('customer'), Role.customer);
      expect(() => Role.parse('OWNER'), throwsArgumentError);
      expect(() => Role.parse(''), throwsArgumentError);
    });

    test('only admin and staff belong in the staff app', () {
      expect(Role.admin.usesStaffApp, isTrue);
      expect(Role.staff.usesStaffApp, isTrue);
      expect(Role.customer.usesStaffApp, isFalse);
    });

    test('admin holds the whole catalogue implicitly, the others hold none', () {
      expect(Role.admin.implicitPermissions, Permission.values.toSet());
      expect(Role.admin.implicitPermissions, hasLength(26));
      expect(Role.staff.implicitPermissions, isEmpty);
      expect(Role.customer.implicitPermissions, isEmpty);
    });

    test('prints the wire name', () {
      expect(Role.customer.toString(), 'CUSTOMER');
    });
  });
}
