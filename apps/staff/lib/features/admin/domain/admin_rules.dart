import 'staff_user.dart';

/// A self-protection rule refused the action (S9.1).
///
/// An administrator can never suspend their own account or edit their own
/// permission set: the UI hides those actions and the write layer refuses them
/// as a second guard before any request reaches the server.
final class SelfProtectionFailure implements Exception {
  const SelfProtectionFailure();
}

/// Whether [user]'s permissions may be edited by [currentUserId].
///
/// Only a STAFF account holds explicit permission rows (an ADMIN holds the
/// catalogue implicitly), and never the signed-in account itself.
bool canEditUserPermissions(AdminUser user, String? currentUserId) =>
    user.role == AdminUserRole.staff && user.id != currentUserId;

/// Whether [user] may be suspended by [currentUserId].
///
/// An ACTIVE account can be suspended, unless it is the signed-in account. A
/// PENDING account is not suspended here: it has no live session and is
/// activated only by its first successful OTP (contract note on the route).
bool canSuspendUser(AdminUser user, String? currentUserId) =>
    user.status == UserStatus.active && user.id != currentUserId;

/// Whether [user] may be activated by an administrator.
bool canActivateUser(AdminUser user) => user.status == UserStatus.suspended;
