import 'me_controller_me_response_customer.dart';
import 'me_controller_me_response_provisioning.dart';
import 'me_controller_me_response_user.dart';

class MeControllerMeResponse {
  const MeControllerMeResponse({required this.user, required this.customer, this.provisioning});

  factory MeControllerMeResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("customer")) {
      throw ArgumentError("Missing required property: customer");
    }
    return MeControllerMeResponse(
      user: MeControllerMeResponseUser.fromJson(json["user"] as Map<String, Object?>),
      customer: json["customer"] == null
          ? null
          : MeControllerMeResponseCustomer.fromJson(json["customer"] as Map<String, Object?>),
      provisioning: json.containsKey("provisioning")
          ? MeControllerMeResponseProvisioning.fromJson(json["provisioning"])
          : null,
    );
  }

  final MeControllerMeResponseUser user;

  final MeControllerMeResponseCustomer? customer;

  final MeControllerMeResponseProvisioning? provisioning;

  static const _knownKeys = <String>{"user", "customer", "provisioning"};

  Map<String, Object?> toJson() => {
    "user": this.user.toJson(),
    "customer": this.customer?.toJson(),
    if (this.provisioning != null) "provisioning": this.provisioning?.toJson(),
  };
}
