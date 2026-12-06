import 'customer_approve_request_locale.dart';
import 'customer_approve_request_type.dart';

class CustomerApproveRequest {
  const CustomerApproveRequest({
    required this.type,
    this.priceListId,
    this.locale = CustomerApproveRequestLocale.ar,
  });

  factory CustomerApproveRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CustomerApproveRequest(
      type: CustomerApproveRequestType.fromJson(json["type"]),
      priceListId: json.containsKey("priceListId") ? json["priceListId"] as String : null,
      locale: json.containsKey("locale")
          ? CustomerApproveRequestLocale.fromJson(json["locale"])
          : CustomerApproveRequestLocale.ar,
    );
  }

  final CustomerApproveRequestType type;

  final String? priceListId;

  final CustomerApproveRequestLocale locale;

  static const _knownKeys = <String>{"type", "priceListId", "locale"};

  Map<String, Object?> toJson() => {
    "type": this.type.toJson(),
    if (this.priceListId != null) "priceListId": this.priceListId,
    "locale": this.locale.toJson(),
  };
}
