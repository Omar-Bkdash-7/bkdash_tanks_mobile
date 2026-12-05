import 'package:bkdash_core/bkdash_core.dart';

import '../session/session.dart';

/// What the signed-in account may do, in one place instead of per screen.
///
/// The UI is gated by the claims **and** the server answers 403 regardless
/// (design/04, privilege confusion): this helper decides whether a button is
/// shown, never whether the action is allowed.
final class Permissions {
  const Permissions({required this.role, this.granted = const <Permission>{}});

  /// The permissions of the session's claims.
  factory Permissions.of(Session session) =>
      Permissions(role: session.role, granted: session.permissions);

  final Role role;

  /// The permissions the server listed in the token.
  final Set<Permission> granted;

  /// Whether the role or a claim covers [permission].
  ///
  /// ADMIN holds the whole catalogue implicitly and CUSTOMER holds none
  /// ([Role.implicitPermissions]): a CUSTOMER token that listed a permission
  /// would not make it hold one, because the role decides what the account is
  /// (design/04, privilege confusion).
  bool can(Permission permission) =>
      role.implicitPermissions.contains(permission) ||
      (role != Role.customer && granted.contains(permission));

  bool canAny(Iterable<Permission> permissions) => permissions.any(can);

  /// For the routes that need all of them, where one is not enough.
  bool canAll(Iterable<Permission> permissions) => permissions.every(can);

  /// The permissions this account holds, for the diagnostics screen.
  Set<Permission> get all => {...role.implicitPermissions, ...granted};

  @override
  String toString() => 'Permissions(${role.wireName}, ${granted.length} granted)';
}
