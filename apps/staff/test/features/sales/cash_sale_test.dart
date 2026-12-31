import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/sales/application/cash_sale_preferences_provider.dart';
import 'package:bkdash_staff/features/sales/application/customers_controller.dart';
import 'package:bkdash_staff/features/sales/application/official_rates.dart';
import 'package:bkdash_staff/features/sales/application/payments_controller.dart';
import 'package:bkdash_staff/features/sales/application/price_lists_controller.dart';
import 'package:bkdash_staff/features/sales/data/cash_sale_preferences.dart';
import 'package:bkdash_staff/features/sales/data/catalogue_repository.dart';
import 'package:bkdash_staff/features/sales/data/customers_repository.dart';
import 'package:bkdash_staff/features/sales/data/exchange_rates_repository.dart';
import 'package:bkdash_staff/features/sales/data/payments_repository.dart';
import 'package:bkdash_staff/features/sales/data/price_lists_repository.dart';
import 'package:bkdash_staff/features/sales/domain/cash_sale.dart';
import 'package:bkdash_staff/features/sales/domain/catalogue_item.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/domain/invoice.dart';
import 'package:bkdash_staff/features/sales/domain/official_rates.dart';
import 'package:bkdash_staff/features/sales/domain/payment.dart';
import 'package:bkdash_staff/features/sales/domain/price_list.dart';
import 'package:bkdash_staff/features/sales/domain/statement.dart';
import 'package:bkdash_staff/features/sales/presentation/cash_sale_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/cash_sale_totals_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/staff_harness.dart';

Map<String, Object?> itemBody() => <String, Object?>{
  'itemId': 'i-1',
  'sku': 'CEM-1',
  'name': 'Cement',
  'unitCode': 'bag',
  'isActive': true,
};

Map<String, Object?> customerBody({
  String id = 'c-1',
  String code = 'W-1',
  String type = 'WALK_IN',
  String name = 'Walk-in',
  String? priceListId = 'pl-1',
}) => <String, Object?>{
  'customerId': id,
  'code': code,
  'type': type,
  'status': 'ACTIVE',
  'name': name,
  'contactName': null,
  'phone': null,
  'email': null,
  'address': null,
  'city': null,
  'userId': null,
  'priceListId': priceListId,
  'creditLimitBase': null,
  'paymentTermsDays': null,
  'taxNumber': null,
  'mergedIntoId': null,
  'notes': null,
};

Map<String, Object?> priceListBody({bool syp = true, bool usd = false}) => <String, Object?>{
  'priceListId': 'pl-1',
  'code': 'DEFAULT',
  'name': 'Default',
  'isDefault': true,
  'isActive': true,
  'items': <Object?>[
    if (syp)
      <String, Object?>{
        'itemId': 'i-1',
        'itemSku': 'CEM-1',
        'itemName': 'Cement',
        'currency': 'SYP',
        'minQty': '1',
        'unitPrice': '6000',
        'updatedAt': '2026-01-01T00:00:00Z',
      },
    if (usd)
      <String, Object?>{
        'itemId': 'i-1',
        'itemSku': 'CEM-1',
        'itemName': 'Cement',
        'currency': 'USD',
        'minQty': '1',
        'unitPrice': '4',
        'updatedAt': '2026-01-01T00:00:00Z',
      },
  ],
};

Map<String, Object?> invoiceBody({String total = '6000'}) => <String, Object?>{
  'invoiceId': 'inv-1',
  'invoiceNo': 'INV-1',
  'orderId': null,
  'customerId': 'c-1',
  'customerName': 'Walk-in',
  'customerPhone': null,
  'status': 'CONFIRMED',
  'paymentStatus': 'PAID',
  'deliveryStatus': 'NOT_REQUIRED',
  'stockError': null,
  'currency': 'SYP',
  'fxRate': '1',
  'invoiceDate': '2026-01-02',
  'dueDate': null,
  'deliveryMethod': 'PICKUP',
  'deliveryAddress': null,
  'deliveryFee': '0',
  'deliveredAt': null,
  'subtotal': total,
  'discountAmount': '0',
  'taxAmount': '0',
  'total': total,
  'totalBase': total,
  'cogsBase': null,
  'paidAmount': total,
  'note': null,
  'version': 1,
  'lines': <Object?>[
    <String, Object?>{
      'lineId': 'l-1',
      'orderLineId': null,
      'lineNo': 1,
      'itemId': 'i-1',
      'itemSku': 'CEM-1',
      'itemName': 'Cement',
      'unitCode': 'bag',
      'quantity': '1',
      'unitPrice': '6000',
      'discountAmount': '0',
      'lineTotal': total,
      'unitCostBase': null,
      'returnedQty': '0',
    },
  ],
};

Map<String, Object?> paymentBody({String tender = '10000', String settle = '6000'}) =>
    <String, Object?>{
      'paymentId': 'pay-9',
      'receiptNo': 'RCP-9',
      'customerId': 'c-1',
      'status': 'CONFIRMED',
      'paymentDate': '2026-01-02',
      'tenderCurrency': 'SYP',
      'tenderAmount': tender,
      'fxRate': '1',
      'baseAmount': settle,
      'settleCurrency': 'SYP',
      'settleAmount': settle,
      'method': 'CASH',
      'accountId': null,
      'reference': null,
      'note': null,
      'receivedBy': 'staff-user-1',
      'unallocated': '0',
      'voidedAt': null,
      'voidedBy': null,
      'voidReason': null,
      'allocations': <Object?>[],
    };

final class _FakeCustomers implements CustomersSource {
  bool failureOnWalkIn = false;
  AppFailure? failure;
  CustomerType? lastType;
  String? lastSearch;

  final List<Map<String, Object?>> rows = <Map<String, Object?>>[
    customerBody(),
    customerBody(id: 'c-2', code: 'C-2', type: 'RETAIL', name: 'ACME Trading'),
  ];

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
    lastType = type;
    lastSearch = search;
    if (failureOnWalkIn && type == CustomerType.walkIn) {
      throw const NetworkFailure(message: 'offline');
    }
    final AppFailure? error = failure;
    if (error != null) throw error;
    Iterable<Map<String, Object?>> found = rows;
    if (type != null) found = found.where((row) => row['type'] == type.wireName);
    if (status != null) found = found.where((row) => row['status'] == status.wireName);
    if (search != null) {
      found = found.where((row) => (row['name']! as String).contains(search));
    }
    final List<Map<String, Object?>> page = found.toList();
    return CustomerPage.fromJson(<String, Object?>{
      'customers': page,
      'total': page.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Customer> get(String customerId) async =>
      Customer.fromJson(rows.firstWhere((row) => row['customerId'] == customerId));

  @override
  Future<Customer> create(CustomerWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<Customer> update(
    String customerId,
    CustomerWrite write, {
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<Customer> approve(
    String customerId, {
    required CustomerType type,
    String? priceListId,
    String locale = 'ar',
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<CustomerMergeResult> merge(
    String customerId, {
    required String intoCustomerId,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<StatementEntry> openingBalance(
    String customerId,
    OpeningBalanceWrite write, {
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<CustomerStatement> statement(
    String customerId, {
    required String currency,
    String? from,
    String? to,
    StatementFormat format = StatementFormat.json,
  }) => throw UnimplementedError();
}

final class _FakeCatalogue implements CatalogueSource {
  bool forbidden = false;
  String? lastSearch;

  @override
  Future<CataloguePage> list({String? search, int limit = 50, int offset = 0}) async {
    lastSearch = search;
    if (forbidden) throw const ForbiddenFailure();
    final bool found = search != null && search.toUpperCase().contains('CEM');
    return CataloguePage.fromJson(<String, Object?>{
      'items': <Object?>[if (found) itemBody()],
      'total': found ? 1 : 0,
      'limit': limit,
      'offset': offset,
    });
  }
}

final class _FakePriceLists implements PriceListsSource {
  _FakePriceLists({this.syp = true, this.usd = false});

  bool syp;
  bool usd;
  bool missingTier = false;
  AppFailure? failure;
  int calls = 0;

  @override
  Future<PriceListDetail> get(String priceListId) async {
    calls++;
    final AppFailure? error = failure;
    if (error != null) throw error;
    final Map<String, Object?> body = priceListBody(syp: syp, usd: usd);
    if (missingTier) body['items'] = <Object?>[];
    return PriceListDetail.fromJson(body);
  }

  @override
  Future<PriceListPage> list({
    String? search,
    bool includeInactive = false,
    int limit = 20,
    int offset = 0,
  }) => throw UnimplementedError();

  @override
  Future<PriceListDetail> create({
    required String code,
    required String name,
    bool isDefault = false,
    bool isActive = true,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<PriceListDetail> update(
    String priceListId, {
    String? code,
    String? name,
    bool? isDefault,
    bool? isActive,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<PriceListDetail> upsertItems(
    String priceListId,
    List<PriceListItemInput> items, {
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<PriceListDetail> removeItem(
    String priceListId, {
    required String itemId,
    required String currency,
    required String minQty,
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

final class _FakePayments implements PaymentsSource {
  CashSaleDraft? lastDraft;
  final List<String> keys = <String>[];
  AppFailure? createFailure;
  String? deviationWarning;
  int cashSales = 0;

  @override
  Future<CashSaleResult> cashSale(CashSaleDraft draft, {required String idempotencyKey}) async {
    cashSales++;
    lastDraft = draft;
    keys.add(idempotencyKey);
    final AppFailure? failure = createFailure;
    if (failure != null) throw failure;
    return CashSaleResult(
      invoice: Invoice.fromJson(invoiceBody()),
      payment: Payment.fromJson(paymentBody()),
      deviationWarning: deviationWarning,
    );
  }

  @override
  Future<PaymentPage> list({int limit = 20, int offset = 0}) => throw UnimplementedError();

  @override
  Future<Payment> get(String paymentId) => throw UnimplementedError();

  @override
  Future<PaymentResult> create(PaymentDraft draft, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<PaymentResult> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

final class _FakeRates implements ExchangeRatesSource {
  const _FakeRates({this.usdRate = '12500'});

  final String? usdRate;

  @override
  Future<OfficialRates> current() async => OfficialRates.fromJson(<String, Object?>{
    'baseCurrency': 'SYP',
    'rates': <Object?>[
      if (usdRate != null)
        <String, Object?>{
          'currency': 'USD',
          'rate': usdRate,
          'effectiveAt': '2026-01-01T00:00:00Z',
        },
    ],
  });
}

final class _MemoryCashSalePreferences implements CashSalePreferences {
  _MemoryCashSalePreferences([this.last]);

  String? last;

  @override
  Future<String?> lastCurrency() async => last;

  @override
  Future<void> saveLastCurrency(String currency) async {
    last = currency;
  }
}

final class _Backend {
  _Backend({
    _MemoryCashSalePreferences? preferences,
    bool syp = true,
    bool usd = false,
    ExchangeRatesSource? rates,
  }) : preferences = preferences ?? _MemoryCashSalePreferences(),
       prices = _FakePriceLists(syp: syp, usd: usd),
       rates = rates ?? const _FakeRates();

  final _FakeCustomers customers = _FakeCustomers();
  final _FakeCatalogue catalogue = _FakeCatalogue();
  final _FakePriceLists prices;
  final _FakePayments payments = _FakePayments();
  final _MemoryCashSalePreferences preferences;
  final ExchangeRatesSource rates;
}

Future<void> _pump(
  WidgetTester tester,
  _Backend backend, {
  List<String> permissions = const <String>[
    'sales:read',
    'sales:write',
    'sales:pay',
    'inventory:read',
  ],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: '/sales/cash-sale',
    routes: <RouteBase>[
      GoRoute(path: '/sales/cash-sale', builder: (context, state) => const CashSaleScreen()),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        customersRepositoryProvider.overrideWithValue(backend.customers),
        catalogueRepositoryProvider.overrideWithValue(backend.catalogue),
        priceListsRepositoryProvider.overrideWithValue(backend.prices),
        paymentsRepositoryProvider.overrideWithValue(backend.payments),
        exchangeRatesRepositoryProvider.overrideWithValue(backend.rates),
        cashSalePreferencesProvider.overrideWithValue(backend.preferences),
        systemConfigProvider.overrideWith((ref) async => staffTestConfig()),
        clockProvider.overrideWithValue(FixedClock(DateTime.utc(2026, 1, 2, 10))),
      ],
      child: MaterialApp.router(
        theme: BkdTheme.light(brand: BkdBrand.staff),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _searchItem(WidgetTester tester, String term) async {
  await tester.enterText(find.byKey(const Key('cash_sale_item_search')), term);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

Future<void> _addItem(WidgetTester tester) async {
  await _searchItem(tester, 'CEM');
  await tester.tap(find.byKey(const Key('cash_sale_item_i-1')));
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 300, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
}

Future<void> _enterTender(WidgetTester tester, String value) async {
  await _scrollTo(tester, find.byKey(const Key('cash_sale_tender_amount')));
  await tester.enterText(find.byKey(const Key('cash_sale_tender_amount')), value);
  await tester.pumpAndSettle();
}

Future<void> _post(WidgetTester tester) async {
  await _scrollTo(tester, find.byKey(const Key('cash_sale_confirm')));
  await tester.tap(find.byKey(const Key('cash_sale_confirm')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a walk-in sale prices the line, posts one key and shows the receipt', (
    tester,
  ) async {
    final _Backend backend = _Backend();
    await _pump(tester, backend);

    // The walk-in customer is preselected, so the first scan needs no setup.
    expect(find.textContaining('Walk-in'), findsWidgets);
    expect(backend.customers.lastType, CustomerType.walkIn);
    expect(backend.prices.calls, 1);

    await _addItem(tester);
    expect(find.byKey(const Key('cash_sale_qty_i-1')), findsOneWidget);
    expect(
      tester.widget<BkdTextField>(find.byKey(const Key('cash_sale_qty_i-1'))).controller!.text,
      '1',
    );

    await _enterTender(tester, '10000');
    expect(find.textContaining('4,000'), findsOneWidget);

    await _post(tester);

    final CashSaleDraft draft = backend.payments.lastDraft!;
    expect(draft.customerId, 'c-1');
    expect(draft.currency, 'SYP');
    expect(draft.fxRate, '1');
    expect(draft.invoiceDate?.iso8601, '2026-01-02');
    expect(draft.lines.single.itemId, 'i-1');
    expect(draft.lines.single.quantity.toApiString(), '1');
    expect(draft.tenderCurrency, 'SYP');
    // A same-currency full payment sends the settle amount the server accepts;
    // the change stays the counter calculation from the cash received.
    expect(draft.tenderAmount, '6000.00');
    expect(draft.tenderFxRate, '1');
    expect(draft.method, PaymentMethod.cash);
    expect(backend.payments.keys, hasLength(1));

    // The posted page names the invoice and offers the printable receipt.
    expect(find.text('Sale posted'), findsWidgets);
    expect(find.text('INV-1'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
    expect(backend.preferences.last, 'SYP');

    await tester.scrollUntilVisible(
      find.byKey(const Key('cash_sale_new')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('cash_sale_new')));
    await tester.pumpAndSettle();
    expect(find.text('Add at least one item.'), findsOneWidget);
  });

  testWidgets('a second scan raises the quantity instead of adding a line', (tester) async {
    final _Backend backend = _Backend();
    await _pump(tester, backend);

    await _addItem(tester);
    await _addItem(tester);

    expect(find.byKey(const Key('cash_sale_qty_i-1')), findsOneWidget);
    expect(
      tester.widget<BkdTextField>(find.byKey(const Key('cash_sale_qty_i-1'))).controller!.text,
      '2',
    );
  });

  testWidgets('a tender below the total is refused before the write', (tester) async {
    final _Backend backend = _Backend();
    await _pump(tester, backend);

    await _addItem(tester);
    await _enterTender(tester, '5000');
    await _post(tester);

    expect(find.text('The amount is less than the total.'), findsOneWidget);
    expect(backend.payments.keys, isEmpty);
  });

  testWidgets('an item with no tier is refused before the write', (tester) async {
    final _Backend backend = _Backend();
    backend.prices.missingTier = true;
    await _pump(tester, backend);

    await _addItem(tester);
    await _enterTender(tester, '10000');
    await _post(tester);

    expect(find.text('No price for this item in the sale currency.'), findsOneWidget);
    expect(backend.payments.keys, isEmpty);
  });

  testWidgets('a failed post keeps the same key for the retry', (tester) async {
    final _Backend backend = _Backend();
    backend.payments.createFailure = const TimeoutFailure();
    await _pump(tester, backend);

    await _addItem(tester);
    await _enterTender(tester, '10000');
    await _post(tester);
    expect(backend.payments.cashSales, 1);

    backend.payments.createFailure = null;
    await _scrollTo(tester, find.byKey(const Key('cash_sale_confirm')));
    await tester.tap(find.byKey(const Key('cash_sale_confirm')));
    await tester.pumpAndSettle();

    // One intent keeps one key, so the server replays the first sale instead of
    // posting a second one.
    expect(backend.payments.cashSales, 2);
    expect(backend.payments.keys, hasLength(2));
    expect(backend.payments.keys.toSet(), hasLength(1));
  });

  testWidgets('a server refusal shows its localised message and support code', (tester) async {
    final _Backend backend = _Backend();
    backend.payments.createFailure = const BusinessFailure(
      'payments_allocated',
      correlationId: 'corr-1',
    );
    await _pump(tester, backend);

    await _addItem(tester);
    await _enterTender(tester, '10000');
    await _post(tester);

    expect(find.textContaining('Payments are allocated to this document'), findsOneWidget);
    expect(find.textContaining('corr-1'), findsOneWidget);
  });

  testWidgets('the server deviation warning is shown on the posted sale', (tester) async {
    final _Backend backend = _Backend();
    backend.payments.deviationWarning = 'USD 16000 vs official 14500 (10.34% off, limit 5%)';
    await _pump(tester, backend);

    await _addItem(tester);
    await _enterTender(tester, '10000');
    await _post(tester);

    expect(find.textContaining('10.34%'), findsOneWidget);
  });

  testWidgets('a retail customer is searched and selected', (tester) async {
    final _Backend backend = _Backend();
    backend.customers.failureOnWalkIn = true;
    await _pump(tester, backend);

    await tester.enterText(find.byKey(const Key('cash_sale_customer_search')), 'ACME');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cash_sale_customer_c-2')));
    await tester.pumpAndSettle();

    expect(find.textContaining('ACME Trading'), findsWidgets);
    expect(backend.customers.lastSearch, 'ACME');
  });

  testWidgets('an empty customer search shows its message', (tester) async {
    final _Backend backend = _Backend();
    await _pump(tester, backend);

    await tester.enterText(find.byKey(const Key('cash_sale_customer_search')), 'missing');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('No customer matched'), findsOneWidget);
  });

  testWidgets('an unknown item says no item matched', (tester) async {
    final _Backend backend = _Backend();
    await _pump(tester, backend);

    await _searchItem(tester, 'ZZZ');

    expect(find.text('No item matched'), findsOneWidget);
  });

  testWidgets('a forbidden catalogue says item search is unavailable', (tester) async {
    final _Backend backend = _Backend();
    backend.catalogue.forbidden = true;
    await _pump(tester, backend);

    await _searchItem(tester, 'CEM');

    expect(
      find.text('You cannot read the catalogue, so item search is not available.'),
      findsOneWidget,
    );
  });

  testWidgets('a cross-currency sale shows the official rate and its base total', (tester) async {
    final _Backend backend = _Backend(usd: true);
    await _pump(tester, backend);

    await _addItem(tester);
    await _scrollTo(tester, find.text('Sale currency'));
    await tester.tap(find.text('USD').first);
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.textContaining('Official rate'));
    expect(find.textContaining('12500'), findsOneWidget);

    await _scrollTo(tester, find.text('Total in base currency'));
    expect(find.textContaining('50,000'), findsOneWidget);

    await _enterTender(tester, '5');
    await _post(tester);

    final CashSaleDraft draft = backend.payments.lastDraft!;
    expect(draft.currency, 'USD');
    expect(draft.fxRate, '12500');
    expect(draft.tenderCurrency, 'USD');
    // Same currency as the sale: the settle total travels, not the 5 received.
    expect(draft.tenderAmount, '4.00');
    expect(draft.tenderFxRate, '12500');
    expect(draft.lines.single.quantity.toApiString(), '1');
  });

  testWidgets('a USD-only tier sold in SYP is converted at the official rate', (tester) async {
    final _Backend backend = _Backend(syp: false, usd: true);
    await _pump(tester, backend);

    await _addItem(tester);
    await _scrollTo(tester, find.text('Total'));
    final CashSaleTotalsSection totals = tester.widget(find.byType(CashSaleTotalsSection));
    expect(totals.totalText, contains('50,000'));
    expect(totals.baseTotalText, contains('50,000'));

    await _enterTender(tester, '50000');
    await _post(tester);

    final CashSaleDraft draft = backend.payments.lastDraft!;
    expect(draft.currency, 'SYP');
    expect(draft.fxRate, '1');
    expect(draft.tenderCurrency, 'SYP');
    expect(draft.tenderAmount, '50000.00');
  });

  testWidgets('a SYP-only tier sold in USD is converted at the official rate', (tester) async {
    final _Backend backend = _Backend();
    await _pump(tester, backend);

    await _addItem(tester);
    await _scrollTo(tester, find.text('Sale currency'));
    await tester.tap(find.text('USD').first);
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.textContaining('Official rate'));
    expect(find.textContaining('12500'), findsOneWidget);

    final CashSaleTotalsSection totals = tester.widget(find.byType(CashSaleTotalsSection));
    expect(totals.totalText, contains('0.48'));
    expect(totals.baseTotalText, contains('6,000'));

    await _enterTender(tester, '0.48');
    await _post(tester);

    final CashSaleDraft draft = backend.payments.lastDraft!;
    expect(draft.currency, 'USD');
    expect(draft.fxRate, '12500');
    expect(draft.tenderCurrency, 'USD');
    expect(draft.tenderAmount, '0.48');
    expect(draft.tenderFxRate, '12500');
  });

  testWidgets('a tier in the other currency without a rate has no price', (tester) async {
    final _Backend backend = _Backend(rates: const _FakeRates(usdRate: null));
    await _pump(tester, backend);

    await _addItem(tester);
    await _scrollTo(tester, find.text('Sale currency'));
    await tester.tap(find.text('USD').first);
    await tester.pumpAndSettle();

    final CashSaleTotalsSection totals = tester.widget(find.byType(CashSaleTotalsSection));
    expect(totals.totalText, '—');
    expect(totals.baseTotalText, '—');

    await _enterTender(tester, '1');
    await _post(tester);

    expect(find.text('No price for this item in the sale currency.'), findsOneWidget);
    expect(backend.payments.keys, isEmpty);
  });

  testWidgets('the last tender currency is preselected', (tester) async {
    final _Backend backend = _Backend(preferences: _MemoryCashSalePreferences('USD'));
    await _pump(tester, backend);

    await _scrollTo(tester, find.byKey(const Key('cash_sale_tender_amount')));
    final BkdTextField tender = tester.widget<BkdTextField>(
      find.byKey(const Key('cash_sale_tender_amount')),
    );
    expect(tender.suffixText, 'USD');
  });

  testWidgets('a cash sale without sales:pay cannot post', (tester) async {
    final _Backend backend = _Backend();
    await _pump(tester, backend, permissions: const <String>['sales:read', 'sales:write']);

    await _addItem(tester);
    await _enterTender(tester, '10000');
    await _post(tester);

    expect(backend.payments.cashSales, 0);
  });

  testWidgets('the printable receipt opens from the posted sale', (tester) async {
    final _Backend backend = _Backend();
    await _pump(tester, backend);

    await _addItem(tester);
    await _enterTender(tester, '10000');
    await _post(tester);

    await _scrollTo(tester, find.byKey(const Key('cash_sale_receipt')));
    await tester.tap(find.byKey(const Key('cash_sale_receipt')));
    await tester.pumpAndSettle();

    expect(find.text('Cash sale receipt'), findsWidgets);
    expect(find.text('Share the PDF'), findsOneWidget);
  });

  test('the preference store round-trips the tender currency', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferencesCashSalePreferences preferences = SharedPreferencesCashSalePreferences();

    expect(await preferences.lastCurrency(), isNull);
    await preferences.saveLastCurrency('USD');
    expect(await preferences.lastCurrency(), 'USD');
  });
}
