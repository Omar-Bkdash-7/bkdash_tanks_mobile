import 'package:bkdash_api_client/bkdash_api_client.dart';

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

  /// Maps one `GET /me` answer to the gate.
  ///
  /// Both halves of the contract are read: `provisioning` says whether the
  /// sales record exists and `customer.status` says whether it is usable. A
  /// gateway older than the `provisioning` field still works, because a null
  /// customer is the same fact as `PENDING`.
  factory AccountProfile.fromResponse(MeControllerMeResponse response) {
    final MeControllerMeResponseCustomer? customer = response.customer;
    final String? provisioning = response.provisioning?.toJson();
    if (customer == null || provisioning == 'PENDING') {
      return AccountProfile(
        userId: response.user.userId,
        gate: CustomerGate.notProvisioned,
        wireStatus: null,
      );
    }

    return AccountProfile(
      userId: response.user.userId,
      customerId: customer.customerId,
      gate: _gateOf(customer.status),
      wireStatus: customer.status.toJson(),
    );
  }

  /// The user id from the verified token/profile, the owner of any local data.
  final String userId;

  final CustomerGate gate;

  /// The contract's status string, kept for diagnostics and logs.
  final String? wireStatus;

  /// The sales customer id; null while the record does not exist yet.
  final String? customerId;

  bool get isProvisioned => gate != CustomerGate.notProvisioned;

  bool get canUseShell => gate == CustomerGate.active;

  static CustomerGate _gateOf(MeControllerMeResponseCustomerStatus status) {
    if (status is! MeControllerMeResponseCustomerStatusKnown) {
      // A status this build does not know is not a reason to open the shell.
      return CustomerGate.blocked;
    }
    return switch (status.value) {
      MeControllerMeResponseCustomerStatusValue.active => CustomerGate.active,
      MeControllerMeResponseCustomerStatusValue.pendingApproval => CustomerGate.pendingApproval,
      MeControllerMeResponseCustomerStatusValue.blocked ||
      MeControllerMeResponseCustomerStatusValue.merged => CustomerGate.blocked,
    };
  }

  @override
  String toString() => 'AccountProfile($gate, ${wireStatus ?? 'not provisioned'})';
}
