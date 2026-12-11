import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_staff/app/routes.dart';
import 'package:bkdash_staff/features/navigation/domain/staff_module.dart';
import 'package:flutter_test/flutter_test.dart';

/// One persona: a role and the permissions its claims carry.
final class _Persona {
  const _Persona(this.name, this.permissions, this.visible, this.primary, this.more);

  final String name;
  final Permissions permissions;
  final List<StaffModuleId> visible;
  final List<StaffModuleId> primary;
  final List<StaffModuleId> more;
}

void main() {
  const _Persona admin = _Persona(
    'administrator',
    Permissions(role: Role.admin),
    <StaffModuleId>[
      StaffModuleId.home,
      StaffModuleId.sales,
      StaffModuleId.inventory,
      StaffModuleId.production,
      StaffModuleId.procurement,
      StaffModuleId.hr,
      StaffModuleId.finance,
      StaffModuleId.admin,
    ],
    <StaffModuleId>[
      StaffModuleId.home,
      StaffModuleId.sales,
      StaffModuleId.inventory,
      StaffModuleId.production,
    ],
    <StaffModuleId>[
      StaffModuleId.procurement,
      StaffModuleId.hr,
      StaffModuleId.finance,
      StaffModuleId.admin,
    ],
  );

  const _Persona blank = _Persona(
    'no permissions',
    Permissions(role: Role.staff),
    <StaffModuleId>[StaffModuleId.home],
    <StaffModuleId>[StaffModuleId.home],
    <StaffModuleId>[],
  );

  const _Persona sales = _Persona(
    'sales clerk',
    Permissions(role: Role.staff, granted: <Permission>{Permission.salesRead}),
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.sales],
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.sales],
    <StaffModuleId>[],
  );

  const _Persona warehouse = _Persona(
    'warehouse',
    Permissions(role: Role.staff, granted: <Permission>{Permission.inventoryRead}),
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.inventory],
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.inventory],
    <StaffModuleId>[],
  );

  const _Persona production = _Persona(
    'production supervisor',
    Permissions(role: Role.staff, granted: <Permission>{Permission.productionRead}),
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.production],
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.production],
    <StaffModuleId>[],
  );

  const _Persona procurement = _Persona(
    'procurement clerk',
    Permissions(role: Role.staff, granted: <Permission>{Permission.procurementRead}),
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.procurement],
    <StaffModuleId>[StaffModuleId.home],
    <StaffModuleId>[StaffModuleId.procurement],
  );

  const _Persona hr = _Persona(
    'hr officer',
    Permissions(role: Role.staff, granted: <Permission>{Permission.hrRead}),
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.hr],
    <StaffModuleId>[StaffModuleId.home],
    <StaffModuleId>[StaffModuleId.hr],
  );

  const _Persona finance = _Persona(
    'finance officer',
    Permissions(role: Role.staff, granted: <Permission>{Permission.financeRead}),
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.finance],
    <StaffModuleId>[StaffModuleId.home],
    <StaffModuleId>[StaffModuleId.finance],
  );

  const _Persona reports = _Persona(
    'reports reader',
    Permissions(role: Role.staff, granted: <Permission>{Permission.reportsRead}),
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.finance],
    <StaffModuleId>[StaffModuleId.home],
    <StaffModuleId>[StaffModuleId.finance],
  );

  const _Persona userAdmin = _Persona(
    'staff user manager',
    Permissions(role: Role.staff, granted: <Permission>{Permission.usersManage}),
    <StaffModuleId>[StaffModuleId.home, StaffModuleId.admin],
    <StaffModuleId>[StaffModuleId.home],
    <StaffModuleId>[StaffModuleId.admin],
  );

  const List<_Persona> personas = <_Persona>[
    admin,
    blank,
    sales,
    warehouse,
    production,
    procurement,
    hr,
    finance,
    reports,
    userAdmin,
  ];

  for (final persona in personas) {
    group(persona.name, () {
      test('sees exactly its modules', () {
        expect(visibleModules(persona.permissions).map((module) => module.id), persona.visible);
      });

      test('has the expected bottom bar', () {
        expect(primaryModules(persona.permissions).map((module) => module.id), persona.primary);
      });

      test('has the expected More list', () {
        expect(moreModules(persona.permissions).map((module) => module.id), persona.more);
      });
    });
  }

  test('no session sees no module at all', () {
    expect(visibleModules(null), isEmpty);
    expect(primaryModules(null), isEmpty);
    expect(moreModules(null), isEmpty);
  });

  test('a customer never holds a staff module, even with a listed permission', () {
    const Permissions customer = Permissions(
      role: Role.customer,
      granted: <Permission>{Permission.salesRead, Permission.usersManage},
    );

    expect(visibleModules(customer).map((module) => module.id), <StaffModuleId>[
      StaffModuleId.home,
    ]);
  });

  test('every registry route is one the router knows', () {
    for (final module in staffModules) {
      expect(AppRoutes.known, contains(module.route));
      expect(moduleForRoute(module.route), same(module));
      if (module.id != StaffModuleId.home) {
        expect(module.requiresAny, isNotEmpty, reason: '${module.id} must declare a gate');
      }
    }
    expect(moduleForRoute(AppRoutes.more), isNull);
    expect(moduleForRoute(AppRoutes.home), isNotNull);
    expect(moduleForRoute(AppRoutes.order('o-1')), same(moduleForRoute(AppRoutes.sales)));
    expect(moduleForRoute('/salesman'), isNull);
  });

  test('the bottom bar and More together are the visible registry', () {
    for (final persona in personas) {
      expect(<StaffModuleId>[
        ...primaryModules(persona.permissions).map((module) => module.id),
        ...moreModules(persona.permissions).map((module) => module.id),
      ], persona.visible);
    }
  });
}
