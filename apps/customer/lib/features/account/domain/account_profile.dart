/// The four states the customer account can be in, as the app branches on them.
///
/// The names are the app's, not the wire's: the contract's `MERGED` tombstone
/// is a blocked account for every decision this app makes, and an unknown status
/// from a newer gateway is treated the same way rather than falling through to
/// the shell.
enum CustomerGate { notProvisioned, pendingApproval, active, blocked }

/// The read-only identifiers the account screen shows, straight from `/me`.
///
/// The app never edits these: C5 owns profile changes. [toString] names only the
/// customer code, so a crash report or a log line can never carry the phone,
/// e-mail or address that this value holds.
final class CustomerDetails {
  const CustomerDetails({
    required this.code,
    required this.name,
    this.contactName,
    this.phone,
    this.email,
    this.address,
    this.city,
  });

  /// The sales customer number, the identifier a support agent can look up.
  final String code;

  final String name;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? address;
  final String? city;

  /// Whether any contact channel exists to show.
  bool get hasContact => contactName != null || phone != null || email != null;

  /// Whether any location exists to show.
  bool get hasLocation => address != null || city != null;

  @override
  String toString() => 'CustomerDetails($code)';
}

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
    this.customer,
  });

  /// The user id from the verified token/profile, the owner of any local data.
  final String userId;

  final CustomerGate gate;

  /// The contract's status string, kept for diagnostics and logs.
  final String? wireStatus;

  /// The sales customer id; null while the record does not exist yet.
  final String? customerId;

  /// The read-only profile identifiers; null while the record does not exist.
  final CustomerDetails? customer;

  bool get isProvisioned => gate != CustomerGate.notProvisioned;

  bool get canUseShell => gate == CustomerGate.active;

  @override
  String toString() => 'AccountProfile($gate, ${wireStatus ?? 'not provisioned'})';
}
