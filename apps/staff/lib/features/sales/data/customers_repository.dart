import 'package:dio/dio.dart';

import '../domain/customer.dart';
import '../domain/statement.dart';

/// What the customers screens need from the network; a test supplies its own.
abstract interface class CustomersSource {
  Future<CustomerPage> list({
    String? search,
    CustomerStatus? status,
    CustomerType? type,
    String? priceListId,
    bool includeMerged,
    int limit,
    int offset,
  });

  Future<Customer> get(String customerId);

  /// `GET /v1/customers/:id/statement` for one currency and window.
  Future<CustomerStatement> statement(
    String customerId, {
    required String currency,
    String? from,
    String? to,
    StatementFormat format = StatementFormat.json,
  });
}

/// `GET /v1/customers` and `GET /v1/customers/:id` in the app's types.
///
/// The list sends only the filters design/03 names, and omits the empty ones
/// instead of sending `search=`: the gateway validates its query strictly.
final class CustomersRepository implements CustomersSource {
  CustomersRepository(this._dio);

  final Dio _dio;

  @override
  Future<CustomerPage> list({
    String? search,
    CustomerStatus? status,
    CustomerType? type,
    String? priceListId,
    bool includeMerged = false,
    int limit = 20,
    int offset = 0,
  }) async {
    final String trimmedSearch = search?.trim() ?? '';
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/customers',
      queryParameters: <String, Object?>{
        'search': ?(trimmedSearch.isEmpty ? null : trimmedSearch),
        'status': ?status?.wireName,
        'type': ?type?.wireName,
        'priceListId': ?priceListId,
        'includeMerged': includeMerged ? 'true' : 'false',
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/customers must answer a JSON object');
    }
    return CustomerPage.fromJson(data);
  }

  @override
  Future<Customer> get(String customerId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/customers/$customerId');
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/customers/:id must answer a JSON object');
    }
    final Object? customer = data['customer'];
    if (customer is! Map<String, Object?>) {
      throw const FormatException('GET /v1/customers/:id must carry a customer');
    }
    return Customer.fromJson(customer);
  }

  @override
  Future<CustomerStatement> statement(
    String customerId, {
    required String currency,
    String? from,
    String? to,
    StatementFormat format = StatementFormat.json,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/customers/$customerId/statement',
      queryParameters: <String, Object?>{
        'currency': currency,
        'from': ?from,
        'to': ?to,
        'format': format.wireName,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/customers/:id/statement must answer an object');
    }
    return CustomerStatement.fromJson(data);
  }
}
