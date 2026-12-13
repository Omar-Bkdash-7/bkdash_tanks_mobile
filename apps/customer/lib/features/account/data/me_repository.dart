import 'package:bkdash_api_client/bkdash_api_client.dart';

import '../domain/account_profile.dart';

/// The one reader of `GET /v1/me`.
///
/// The generated client knows the route, the transport knows the failures; this
/// repository only maps the DTO to the app's gate entity, so no screen ever
/// parses a wire status.
final class MeRepository {
  MeRepository(this._client);

  final MeClient _client;

  Future<AccountProfile> load() async {
    return _toProfile(await _client.meControllerMe());
  }

  /// Anonymises the signed-in account and revokes its sessions.
  ///
  /// [idempotencyKey] belongs to the intent, not the attempt: a retry after a
  /// lost answer must replay the first deletion instead of writing twice.
  Future<void> deleteAccount({required String idempotencyKey}) async {
    await _client.meControllerDeleteMe(
      idempotencyKey: idempotencyKey,
      // The generated client puts the key on the header; the app's
      // `IdempotencyInterceptor` validates the intent on `Options.extra` and
      // would reject a DELETE that carried only the header.
      extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
    );
  }
}

/// Maps one `GET /me` answer to the app's gate entity.
///
/// Both halves of the contract are read: `provisioning` says whether the sales
/// record exists and `customer.status` says whether it is usable. A gateway
/// older than the `provisioning` field still works, because a null customer is
/// the same fact as `PENDING`.
AccountProfile _toProfile(MeControllerMeResponse response) {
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
    customer: CustomerDetails(
      code: customer.code,
      name: customer.name,
      contactName: _nonBlank(customer.contactName),
      phone: _nonBlank(customer.phone),
      email: _nonBlank(customer.email),
      address: _nonBlank(customer.address),
      city: _nonBlank(customer.city),
    ),
    gate: _gateOf(customer.status),
    wireStatus: customer.status.toJson(),
  );
}

/// An absent field and an empty string mean the same thing on screen: no value.
String? _nonBlank(String? value) {
  final String? trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

CustomerGate _gateOf(MeControllerMeResponseCustomerStatus status) {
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
