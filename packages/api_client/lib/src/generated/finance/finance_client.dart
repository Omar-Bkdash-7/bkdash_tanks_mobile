import 'dart:convert' as convert;

import 'package:dio/dio.dart' show Dio, Options, ResponseType, CancelToken;

import 'models/accounts_controller_create_request.dart'
    as models
    show AccountsControllerCreateRequest;
import 'models/exchange_rates_controller_current_response.dart'
    as models
    show ExchangeRatesControllerCurrentResponse;
import 'models/exchange_rates_controller_history_response.dart'
    as models
    show ExchangeRatesControllerHistoryResponse;
import 'models/exchange_rates_controller_set_request.dart'
    as models
    show ExchangeRatesControllerSetRequest;
import 'models/exchange_rates_controller_set_response.dart'
    as models
    show ExchangeRatesControllerSetResponse;
import 'models/expense_categories_list_response.dart' as models show ExpenseCategoriesListResponse;
import 'models/expenses_controller_list_sort.dart' as models show ExpensesControllerListSort;
import 'models/finance_account_create_response.dart' as models show FinanceAccountCreateResponse;
import 'models/finance_accounts_list_response.dart' as models show FinanceAccountsListResponse;
import 'models/finance_cash_flow_report.dart' as models show FinanceCashFlowReport;
import 'models/finance_expense_create_request.dart' as models show FinanceExpenseCreateRequest;
import 'models/finance_expense_create_response.dart' as models show FinanceExpenseCreateResponse;
import 'models/finance_expense_report.dart' as models show FinanceExpenseReport;
import 'models/finance_expenses_list_response.dart' as models show FinanceExpensesListResponse;
import 'models/finance_profit_loss_report.dart' as models show FinanceProfitLossReport;
import 'models/finance_tank_cost_report.dart' as models show FinanceTankCostReport;
import 'models/finance_transfer_create_request.dart' as models show FinanceTransferCreateRequest;
import 'models/finance_transfer_create_response.dart' as models show FinanceTransferCreateResponse;
import 'models/finance_transfers_list_response.dart' as models show FinanceTransfersListResponse;
import 'models/transfers_controller_list_sort.dart' as models show TransfersControllerListSort;

class FinanceClient {
  FinanceClient(this._transport);

  final Dio _transport;

  /// List the financial accounts with their balances
  Future<models.FinanceAccountsListResponse> accountsControllerList({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/accounts",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.FinanceAccountsListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Open a cashbox or bank account with its opening balance
  ///
  /// The go-live opening of flow 5. A code already in use is 409 duplicate_code; a second default for the currency is 409 duplicate_default (choosing a default is the update route).
  Future<models.FinanceAccountCreateResponse> accountsControllerCreate({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.AccountsControllerCreateRequest body,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "POST",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/accounts",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.FinanceAccountCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Read the current official exchange rate per currency
  ///
  /// Base units per one unit of each non-base currency, with the base currency named so the caller never has to guess what 1 means. `current` is the latest row that has taken effect; a future-dated rate is visible in the history below but does not price anything until its instant arrives.
  Future<models.ExchangeRatesControllerCurrentResponse> exchangeRatesControllerCurrent({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/exchange-rates",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.ExchangeRatesControllerCurrentResponse.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  /// Record the official exchange rate
  ///
  /// A new row effective from `effectiveAt` (default: now); the previous rate stays readable as the current one until then. Refused 422 base_currency for the base currency, a bad rate is 400 body_validation.
  Future<models.ExchangeRatesControllerSetResponse> exchangeRatesControllerSet({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.ExchangeRatesControllerSetRequest body,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "POST",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/exchange-rates",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.ExchangeRatesControllerSetResponse.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  /// The current rate per currency (alias of GET /exchange-rates)
  ///
  /// Same answer, same permission as `GET /exchange-rates`; this path is the name P0.3 gives the current-rate read. Use it for new clients.
  Future<models.ExchangeRatesControllerCurrentResponse> exchangeRatesControllerCurrentAlias({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/exchange-rates/current",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.ExchangeRatesControllerCurrentResponse.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  /// The rate log, newest first, keyset-paged
  ///
  /// Every recorded rate, newest `effectiveAt` first, including a row whose instant is still in the future (a queued rate is a fact the finance screen must show; `current` is the route that filters to now). `from`/`to` bound `effectiveAt` inclusively, `currency` narrows to one currency, `limit` is capped at 200. `nextCursor: null` means the last page; otherwise send the cursor back as `cursor`. The cursor is a keyset (`effectiveAt`, then id), not an offset, so a rate entered between two pages can neither duplicate nor skip a row. `from` after `to` or a cursor this route did not issue is `400 body_validation`.
  Future<models.ExchangeRatesControllerHistoryResponse> exchangeRatesControllerHistory({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,

    /// The `nextCursor` of the previous page.
    String? cursor,
    int? limit,

    /// Inclusive upper bound on `effectiveAt` (ISO 8601).
    String? to,

    /// Inclusive lower bound on `effectiveAt` (ISO 8601).
    String? from,

    /// Only this currency.
    String? currency,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/exchange-rates/history",
      options: _options,
      queryParameters: <String, Object?>{
        if (cursor != null) "cursor": cursor,
        if (limit != null) "limit": limit,
        if (to != null) "to": to,
        if (from != null) "from": from,
        if (currency != null) "currency": currency,
      },
      cancelToken: cancelToken,
    );
    return models.ExchangeRatesControllerHistoryResponse.fromJson(
      response.data as Map<String, Object?>,
    );
  }

  /// List the expense categories
  Future<models.ExpenseCategoriesListResponse> expenseCategoriesControllerList({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/expense-categories",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.ExpenseCategoriesListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// List expenses, newest first
  ///
  /// Paged; filter by category, account, status and an inclusive date range. `sort` picks expenseDate_desc (default), expenseDate_asc, amount_desc or amount_asc. Send the previous `nextCursor` back as `cursor` for a keyset page instead of a deep `offset`; `nextCursor: null` means the last page. `cursor` cannot be combined with `offset`. `total` counts the filtered rows.
  Future<models.FinanceExpensesListResponse> expensesControllerList({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,

    /// The `nextCursor` of the previous page.
    String? cursor,
    int? offset,
    int? limit,
    models.ExpensesControllerListSort? sort,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/expenses",
      options: _options,
      queryParameters: <String, Object?>{
        if (cursor != null) "cursor": cursor,
        if (offset != null) "offset": offset,
        if (limit != null) "limit": limit,
        if (sort != null) "sort": sort.toJson(),
      },
      cancelToken: cancelToken,
    );
    return models.FinanceExpensesListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Record an expense
  ///
  /// Posts a negative EXPENSE entry on the account in its currency; the base amount follows the given fxRate.
  Future<models.FinanceExpenseCreateResponse> expensesControllerCreate({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.FinanceExpenseCreateRequest body,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "POST",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/expenses",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.FinanceExpenseCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Read one expense
  Future<models.FinanceExpenseCreateResponse> expensesControllerGet({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String expenseId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(expenseId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/expenses/" + Uri.encodeComponent(expenseId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.FinanceExpenseCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Cash flow per account and currency
  Future<models.FinanceCashFlowReport> reportsControllerCashFlow({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/reports/cash-flow",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.FinanceCashFlowReport.fromJson(response.data as Map<String, Object?>);
  }

  /// Expenses per category
  Future<models.FinanceExpenseReport> reportsControllerExpenses({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/reports/expenses",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.FinanceExpenseReport.fromJson(response.data as Map<String, Object?>);
  }

  /// Revenue, returns, cost of sales, expenses and profit
  Future<models.FinanceProfitLossReport> reportsControllerProfitLoss({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/reports/profit-loss",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.FinanceProfitLossReport.fromJson(response.data as Map<String, Object?>);
  }

  /// Tank cost per produced item
  Future<models.FinanceTankCostReport> reportsControllerTankCost({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/reports/tank-cost",
      options: _options,
      cancelToken: cancelToken,
    );
    return models.FinanceTankCostReport.fromJson(response.data as Map<String, Object?>);
  }

  /// List transfers, newest first
  ///
  /// Paged; filter by either account, status and an inclusive `transferDate` range. `sort` picks transferDate_desc (default), transferDate_asc, amount_desc or amount_asc (the source `fromAmount`). Send the previous `nextCursor` back as `cursor` for a keyset page instead of a deep `offset`; `nextCursor: null` means the last page. `cursor` cannot be combined with `offset`. `total` counts the filtered rows.
  Future<models.FinanceTransfersListResponse> transfersControllerList({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,

    /// The `nextCursor` of the previous page.
    String? cursor,
    int? offset,
    int? limit,
    models.TransfersControllerListSort? sort,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/transfers",
      options: _options,
      queryParameters: <String, Object?>{
        if (cursor != null) "cursor": cursor,
        if (offset != null) "offset": offset,
        if (limit != null) "limit": limit,
        if (sort != null) "sort": sort.toJson(),
      },
      cancelToken: cancelToken,
    );
    return models.FinanceTransfersListResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Transfer between two accounts (a currency exchange when they differ)
  ///
  /// The second amount is derived: base-per-foreign rate, multiplied from the foreign side and divided the other way.
  Future<models.FinanceTransferCreateResponse> transfersControllerCreate({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,

    /// Send one on every write. The same key with the same body replays the first answer instead of performing the write twice; the same key with a different body is 409 key_conflict; an identical request still running is 409 request_in_progress. 8–100 characters, unique per user intent. Auth/session routes and the read-only stock-availability POST are exempt.
    String? idempotencyKey,
    required models.FinanceTransferCreateRequest body,
  }) async {
    final _options = (options ?? Options()).copyWith(
      method: "POST",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      contentType: "application/json",
      headers: {
        for (final entry in (options?.headers ?? const <String, Object?>{}).entries)
          if (entry.key.toLowerCase() != 'content-type') entry.key: entry.value,
        'Accept': "application/json",
        if (idempotencyKey != null) "Idempotency-Key": idempotencyKey,
      },
      validateStatus: (status) => status != null && (status == 201),
    );
    final response = await _transport.request<dynamic>(
      "/v1/transfers",
      options: _options,
      data: convert.jsonEncode(body),
      cancelToken: cancelToken,
    );
    return models.FinanceTransferCreateResponse.fromJson(response.data as Map<String, Object?>);
  }

  /// Read one transfer
  Future<models.FinanceTransferCreateResponse> transfersControllerGet({
    Map<String, Object?> extra = const {
      "openapi.servers": [
        {
          "url": "http://localhost:3000",
          "description": "The local development origin: this document was generated without GATEWAY_PUBLIC_URL(S). Paths already include /v1.",
        },
      ],
      "openapi.security": [
        {"authAccessToken": []},
      ],
      "openapi.securitySchemes": {
        "authAccessToken": {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"},
      },
    },
    CancelToken? cancelToken,
    Options? options,
    required String transferId,
  }) async {
    if (const {'', '.', '..'}.contains(Uri.encodeComponent(transferId))) {
      throw ArgumentError('Invalid path segment.');
    }
    final _options = (options ?? Options()).copyWith(
      method: "GET",
      responseType: ResponseType.json,
      extra: {...?options?.extra, ...extra},
      headers: {...?options?.headers, 'Accept': "application/json"},
      validateStatus: (status) => status != null && (status == 200),
    );
    final response = await _transport.request<dynamic>(
      "/v1/transfers/" + Uri.encodeComponent(transferId),
      options: _options,
      cancelToken: cancelToken,
    );
    return models.FinanceTransferCreateResponse.fromJson(response.data as Map<String, Object?>);
  }
}
