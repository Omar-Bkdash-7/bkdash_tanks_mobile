import 'finance_account_create_response_account.dart';

class FinanceAccountCreateResponse {
  const FinanceAccountCreateResponse({required this.account});

  factory FinanceAccountCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceAccountCreateResponse(
      account: FinanceAccountCreateResponseAccount.fromJson(
        json["account"] as Map<String, Object?>,
      ),
    );
  }

  final FinanceAccountCreateResponseAccount account;

  static const _knownKeys = <String>{"account"};

  Map<String, Object?> toJson() => {"account": this.account.toJson()};
}
