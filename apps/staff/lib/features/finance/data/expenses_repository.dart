import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:dio/dio.dart';

import '../domain/expense.dart';

/// What the expense screens need from the network (S8.2).
abstract interface class ExpensesSource {
  Future<ExpenseCategoryPage> categories({bool? isActive, int limit, int offset});

  /// `GET /v1/expenses` — newest first, optionally filtered.
  Future<ExpensePage> list({
    String? categoryId,
    String? accountId,
    ExpenseStatus? status,
    BusinessDate? from,
    BusinessDate? to,
    int limit,
    int offset,
  });

  /// `GET /v1/expenses/:expenseId`.
  Future<Expense> get(String expenseId);

  /// `POST /v1/expenses`.
  Future<Expense> create(ExpenseCreateWrite write, {required String idempotencyKey});
}

/// The expense routes in the app's types.
///
/// Query parameters follow the gateway's message schema: the gateway validates
/// `GET /v1/expense-categories` and `GET /v1/expenses` with strict Zod objects,
/// so an absent filter is omitted rather than sent empty.
final class ExpensesRepository implements ExpensesSource {
  ExpensesRepository(this._dio);

  final Dio _dio;

  static Options _keyed(String idempotencyKey) => Options(
    headers: <String, Object?>{Idempotency.header: idempotencyKey},
    extra: <String, Object?>{Idempotency.extraKey: idempotencyKey},
  );

  @override
  Future<ExpenseCategoryPage> categories({bool? isActive, int limit = 200, int offset = 0}) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/expense-categories',
      queryParameters: <String, Object?>{'isActive': ?isActive, 'limit': limit, 'offset': offset},
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/expense-categories must answer a JSON object');
    }
    return ExpenseCategoryPage.fromJson(data);
  }

  @override
  Future<ExpensePage> list({
    String? categoryId,
    String? accountId,
    ExpenseStatus? status,
    BusinessDate? from,
    BusinessDate? to,
    int limit = 20,
    int offset = 0,
  }) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/v1/expenses',
      queryParameters: <String, Object?>{
        'categoryId': ?categoryId,
        'accountId': ?accountId,
        'status': ?status?.wireName,
        'from': ?from?.iso8601,
        'to': ?to?.iso8601,
        'limit': limit,
        'offset': offset,
      },
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw const FormatException('GET /v1/expenses must answer a JSON object');
    }
    return ExpensePage.fromJson(data);
  }

  @override
  Future<Expense> get(String expenseId) async {
    final Response<dynamic> response = await _dio.get<dynamic>('/v1/expenses/$expenseId');
    return _expense(response, 'GET /v1/expenses/:expenseId');
  }

  @override
  Future<Expense> create(ExpenseCreateWrite write, {required String idempotencyKey}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/v1/expenses',
      data: write.toJson(),
      options: _keyed(idempotencyKey),
    );
    return _expense(response, 'POST /v1/expenses');
  }

  Expense _expense(Response<dynamic> response, String route) {
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('$route must answer a JSON object');
    }
    final Object? expense = data['expense'];
    if (expense is! Map<String, Object?>) {
      throw FormatException('$route must carry an expense');
    }
    return Expense.fromJson(expense);
  }
}
