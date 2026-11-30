import 'permission.dart';

/// The closed role set of the `users` table (`docs/design/04-auth.md`).
///
/// Role decides what an account *is*; [Permission] decides what a STAFF
/// account may do. ADMIN holds the whole catalogue implicitly, CUSTOMER holds
/// none, and neither is read from a claim the app can edit.
enum Role {
  admin('ADMIN'),
  staff('STAFF'),
  customer('CUSTOMER');

  const Role(this.wireName);

  final String wireName;

  /// Parses the claim value; case-insensitive because the backend writes upper
  /// case but a fixture or a log may not.
  static Role parse(String value) {
    final upper = value.trim().toUpperCase();
    for (final role in Role.values) {
      if (role.wireName == upper) return role;
    }
    throw ArgumentError.value(value, 'role', 'must be ADMIN, STAFF or CUSTOMER');
  }

  /// Whether this account belongs in the staff app at all.
  bool get usesStaffApp => this == Role.admin || this == Role.staff;

  /// The permissions this role holds without a single row in
  /// `user_permissions`: ADMIN everything, CUSTOMER nothing, STAFF only what
  /// the server listed (so this returns an empty set for it).
  Set<Permission> get implicitPermissions => switch (this) {
    Role.admin => Permission.values.toSet(),
    Role.staff => const {},
    Role.customer => const {},
  };

  @override
  String toString() => wireName;
}
