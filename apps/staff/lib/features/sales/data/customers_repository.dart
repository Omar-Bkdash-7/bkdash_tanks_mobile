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

  /// `POST /v1/customers` — staff master data, immediately `ACTIVE`.
  Future<Customer> create(CustomerWrite write, {required String idempotencyKey});

  /// `PATCH /v1/customers/:id` — null clears an optional field.
  Future<Customer> update(String customerId, CustomerWrite write, {required String idempotencyKey});

  /// `POST /v1/customers/:id/approve` — unlocks the customer app account.
  Future<Customer> approve(
    String customerId, {
    required CustomerType type,
    String? priceListId,
    String locale = 'ar',
    required String idempotencyKey,
  });

  /// `POST /v1/customers/:id/merge` — the account moves to the survivor.
  Future<CustomerMergeResult> merge(
    String customerId, {
    required String intoCustomerId,
    required String idempotencyKey,
  });

  /// `POST /v1/customers/:id/opening-balance` — one signed opening entry.
  Future<StatementEntry> openingBalance(
    String customerId,
    OpeningBalanceWrite write, {
    required String idempotencyKey,
  });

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
/// Every write carries an `Idempotency-Key` even where the route only logs it:
/// one convention is cheaper to keep than a list of exceptions.
final class CustomersRepository implements CustomersSource {
  CustomersRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) =>
      Options(headers: <String, Object?>{'Idempotency-Key': idempotencyKey});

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
    return _customerOf(response, 'GET /v1/customers/:id');
  }

  @override
  Future<Customer> create(CustomerWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/customers',
      data: write.toJson(includeNulls: false),
      options: _keyed(idempotencyKey),
    );
    return _customerOf(response, 'POST /v1/customers');
  }

  @override
  Future<Customer> update(
    String customerId,
    CustomerWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/v1/customers/$customerId',
      data: write.toJson(includeNulls: true),
      options: _keyed(idempotencyKey),
    );
    return _customerOf(response, 'PATCH /v1/customers/:id');
  }

  @override
  Future<Customer> approve(
    String customerId, {
    required CustomerType type,
    String? priceListId,
    String locale = 'ar',
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/customers/$customerId/approve',
      data: <String, Object?>{'type': type.wireName, 'priceListId': ?priceListId, 'locale': locale},
      options: _keyed(idempotencyKey),
    );
    return _customerOf(response, 'POST /v1/customers/:id/approve');
  }

  @override
  Future<CustomerMergeResult> merge(
    String customerId, {
    required String intoCustomerId,
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/customers/$customerId/merge',
      data: <String, Object?>{'intoCustomerId': intoCustomerId},
      options: _keyed(idempotencyKey),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/customers/:id/merge must answer an object');
    }
    return CustomerMergeResult.fromJson(data);
  }

  @override
  Future<StatementEntry> openingBalance(
    String customerId,
    OpeningBalanceWrite write, {
    required String idempotencyKey,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/customers/$customerId/opening-balance',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('POST /v1/customers/:id/opening-balance must answer an object');
    }
    final Object? entry = data['entry'];
    if (entry is! Map<String, Object?>) {
      throw const FormatException('the opening-balance answer must carry an entry');
    }
    return StatementEntry.fromJson(entry);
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

  Customer _customerOf(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    final Object? customer = data['customer'];
    if (customer is! Map<String, Object?>) {
      throw FormatException('$route must carry a customer');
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
