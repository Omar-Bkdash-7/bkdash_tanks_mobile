import 'price_list_create_response_price_list.dart';

class PriceListCreateResponse {
  const PriceListCreateResponse({required this.priceList});

  factory PriceListCreateResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PriceListCreateResponse(
      priceList: PriceListCreateResponsePriceList.fromJson(
        json["priceList"] as Map<String, Object?>,
      ),
    );
  }

  final PriceListCreateResponsePriceList priceList;

  static const _knownKeys = <String>{"priceList"};

  Map<String, Object?> toJson() => {"priceList": this.priceList.toJson()};
}
