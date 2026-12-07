/// The four states the customer account can be in, as the app branches on them.
///
/// The names are the app's, not the wire's: the contract's `MERGED` tombstone
/// is a blocked account for every decision this app makes, and an unknown status
/// from a newer gateway is treated the same way rather than falling through to
/// the shell.
enum CustomerGate { notProvisioned, pendingApproval, active, blocked }

/// What `GET /me` says about the signed-in account.
///
/// It is deliberately small: the gate needs the state, the account screen needs
/// who the customer is, and nothing else in this app needs the profile's PII in
/// memory for longer than a screen holds it.
final class AccountProfile {
  const AccountProfile({
    required this.userId,
    required this.gate,
    required this.wireStatus,
    this.customerId,
  });

  /// The user id from the verified token/profile, the owner of any local data.
  final String userId;

  final CustomerGate gate;

  /// The contract's status string, kept for diagnostics and logs.
  final String? wireStatus;

  /// The sales customer id; null while the record does not exist yet.
  final String? customerId;

  bool get isProvisioned => gate != CustomerGate.notProvisioned;

  bool get canUseShell => gate == CustomerGate.active;

  @override
  String toString() => 'AccountProfile($gate, ${wireStatus ?? 'not provisioned'})';
}
