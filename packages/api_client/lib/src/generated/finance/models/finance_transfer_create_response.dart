import 'finance_transfer_create_response_transfer.dart';

class FinanceTransferCreateResponse {
  const FinanceTransferCreateResponse({required this.transfer});

  factory FinanceTransferCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceTransferCreateResponse(
      transfer: FinanceTransferCreateResponseTransfer.fromJson(
        json["transfer"] as Map<String, Object?>,
      ),
    );
  }

  final FinanceTransferCreateResponseTransfer transfer;

  static const _knownKeys = <String>{"transfer"};

  Map<String, Object?> toJson() => {"transfer": this.transfer.toJson()};
}
