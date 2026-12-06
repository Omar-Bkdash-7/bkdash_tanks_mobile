import 'sales_return_create_response_sales_return.dart';

class SalesReturnCreateResponse {
  const SalesReturnCreateResponse({required this.salesReturn});

  factory SalesReturnCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return SalesReturnCreateResponse(
      salesReturn: SalesReturnCreateResponseSalesReturn.fromJson(
        json["salesReturn"] as Map<String, Object?>,
      ),
    );
  }

  final SalesReturnCreateResponseSalesReturn salesReturn;

  static const _knownKeys = <String>{"salesReturn"};

  Map<String, Object?> toJson() => {"salesReturn": this.salesReturn.toJson()};
}
