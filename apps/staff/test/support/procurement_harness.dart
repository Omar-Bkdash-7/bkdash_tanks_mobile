import 'dart:typed_data';

import 'package:bkdash_api_client/bkdash_api_client.dart' show SystemConfig;
import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/finance/application/accounts_controller.dart';
import 'package:bkdash_staff/features/finance/data/accounts_repository.dart';
import 'package:bkdash_staff/features/finance/domain/account.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/data/items_repository.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/item_image.dart';
import 'package:bkdash_staff/features/inventory/domain/item_write.dart';
import 'package:bkdash_staff/features/procurement/application/purchase_invoices_controller.dart';
import 'package:bkdash_staff/features/procurement/application/supplier_payments_controller.dart';
import 'package:bkdash_staff/features/procurement/application/suppliers_controller.dart';
import 'package:bkdash_staff/features/procurement/data/purchase_invoices_repository.dart';
import 'package:bkdash_staff/features/procurement/data/supplier_payments_repository.dart';
import 'package:bkdash_staff/features/procurement/data/suppliers_repository.dart';
import 'package:bkdash_staff/features/procurement/domain/purchase_invoice.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier_payment.dart';
import 'package:bkdash_staff/features/procurement/domain/supplier_statement.dart';
import 'package:bkdash_staff/features/procurement/presentation/purchase_invoice_detail_screen.dart';
import 'package:bkdash_staff/features/procurement/presentation/purchase_invoice_form_screen.dart';
import 'package:bkdash_staff/features/procurement/presentation/purchase_invoices_screen.dart';
import 'package:bkdash_staff/features/procurement/presentation/supplier_detail_screen.dart';
import 'package:bkdash_staff/features/procurement/presentation/supplier_form_screen.dart';
import 'package:bkdash_staff/features/procurement/presentation/supplier_payment_detail_screen.dart';
import 'package:bkdash_staff/features/procurement/presentation/supplier_payment_form_screen.dart';
import 'package:bkdash_staff/features/procurement/presentation/supplier_payments_screen.dart';
import 'package:bkdash_staff/features/procurement/presentation/supplier_statement_screen.dart';
import 'package:bkdash_staff/features/procurement/presentation/suppliers_screen.dart';
import 'package:bkdash_staff/features/sales/application/official_rates.dart';
import 'package:bkdash_staff/features/sales/data/exchange_rates_repository.dart';
import 'package:bkdash_staff/features/sales/domain/official_rates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'staff_harness.dart';

/// One supplier in the contract's shape.
Map<String, Object?> supplierBody({
  String id = 'sup-1',
  String code = 'SUP-1',
  String name = 'Damascus Steel',
  bool active = true,
  String? defaultCurrency = 'SYP',
}) => <String, Object?>{
  'supplierId': id,
  'code': code,
  'name': name,
  'contactName': 'Rami',
  'phone': '0922222222',
  'email': 'rami@example.com',
  'address': null,
  'taxNumber': null,
  'defaultCurrency': defaultCurrency,
  'paymentTermsDays': 30,
  'notes': null,
  'isActive': active,
};

/// A purchase invoice line in the contract's shape.
Map<String, Object?> lineBody({
  String id = 'l-1',
  String itemId = 'item-1',
  String quantity = '2.000',
  String unitCost = '1500.00',
  String unitCostBase = '1500.00',
}) => <String, Object?>{
  'lineId': id,
  'lineNo': 1,
  'itemId': itemId,
  'itemSku': 'SKU-1',
  'itemName': 'Steel bar',
  'unitCode': 'KG',
  'quantity': quantity,
  'unitPrice': unitCost,
  'discountAmount': '0.00',
  'lineTotal': '3000.00',
  'unitCostBase': unitCostBase,
};

/// One purchase invoice in the contract's shape.
Map<String, Object?> purchaseBody({
  String id = 'pi-1',
  String status = 'DRAFT',
  String inventoryStatus = 'NOT_REQUIRED',
  String? inventoryError,
  int version = 1,
  List<Map<String, Object?>>? lines,
}) => <String, Object?>{
  'invoiceId': id,
  'docNo': 'PI-0001',
  'supplierInvoiceNo': 'SUP-INV-7',
  'supplierId': 'sup-1',
  'status': status,
  'inventoryStatus': inventoryStatus,
  'inventoryError': inventoryError,
  'invoiceDate': '2026-02-01',
  'dueDate': '2026-03-01',
  'currency': 'SYP',
  'fxRate': '1',
  'subtotal': '3000.00',
  'taxAmount': '0.00',
  'total': '3000.00',
  'totalBase': '3000.00',
  'paidAmount': '0.00',
  'paymentStatus': 'UNPAID',
  'note': null,
  'version': version,
  'confirmedAt': null,
  'cancelledAt': null,
  'cancelledBy': null,
  'cancelReason': null,
  'lines': lines ?? <Map<String, Object?>>[lineBody()],
};

/// One supplier statement line.
Map<String, Object?> entryBody({
  required String id,
  required String type,
  required String amount,
  String date = '2026-02-01',
  String? note,
  String? sourceId,
}) => <String, Object?>{
  'entryId': id,
  'entryType': type,
  'amount': amount,
  'fxRate': '1',
  'baseAmount': amount,
  'sourceType': 'PURCHASE_INVOICE',
  'sourceId': sourceId,
  'reversalOfId': null,
  'businessDate': date,
  'occurredAt': '${date}T09:00:00.000Z',
  'note': note,
};

/// A suppliers source over a fixed list that records every request.
final class FakeSuppliers implements SuppliersSource {
  FakeSuppliers({
    List<Map<String, Object?>>? rows,
    this.failure,
    this.loadMoreFailure,
    this.openingFailure,
    this.statementFailure,
  }) : rows = rows ?? <Map<String, Object?>>[supplierBody()];

  final List<Map<String, Object?>> rows;
  AppFailure? failure;
  AppFailure? loadMoreFailure;

  /// Fails the next opening-balance write with this failure, once.
  AppFailure? openingFailure;
  AppFailure? statementFailure;

  int calls = 0;
  String? lastSearch;
  int lastOffset = 0;
  int lastLimit = 20;

  SupplierWrite? lastCreate;
  SupplierWrite? lastUpdate;
  String? lastUpdatedId;
  String? lastDeactivatedId;
  SupplierOpeningBalance? lastOpening;
  final List<String> keys = <String>[];
  String? lastStatementCurrency;
  int statementCalls = 0;

  @override
  Future<SupplierPage> list({String? search, int limit = 20, int offset = 0}) async {
    calls++;
    lastSearch = search;
    lastOffset = offset;
    lastLimit = limit;
    final AppFailure? thrown = offset > 0 ? (loadMoreFailure ?? failure) : failure;
    if (thrown != null) throw thrown;
    final String term = (search ?? '').toLowerCase();
    final List<Map<String, Object?>> matched = term.isEmpty
        ? rows
        : rows
              .where(
                (row) =>
                    (row['name']! as String).toLowerCase().contains(term) ||
                    (row['code']! as String).toLowerCase().contains(term),
              )
              .toList();
    return SupplierPage.fromJson(<String, Object?>{
      'suppliers': matched.skip(offset).take(limit).toList(),
      'total': matched.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Supplier> get(String supplierId) async {
    final Map<String, Object?> row = rows.firstWhere(
      (row) => row['supplierId'] == supplierId,
      orElse: () => rows.first,
    );
    return Supplier.fromJson(row);
  }

  @override
  Future<Supplier> create(SupplierWrite write, {required String idempotencyKey}) async {
    lastCreate = write;
    keys.add(idempotencyKey);
    return Supplier.fromJson(<String, Object?>{
      ...supplierBody(),
      'supplierId': 'sup-new',
      'code': write.code,
      'name': write.name,
    });
  }

  @override
  Future<Supplier> update(
    String supplierId,
    SupplierWrite write, {
    required String idempotencyKey,
  }) async {
    lastUpdate = write;
    lastUpdatedId = supplierId;
    keys.add(idempotencyKey);
    return Supplier.fromJson(<String, Object?>{
      ...rows.first,
      'code': write.code,
      'name': write.name,
    });
  }

  @override
  Future<Supplier> deactivate(String supplierId, {required String idempotencyKey}) async {
    lastDeactivatedId = supplierId;
    keys.add(idempotencyKey);
    return Supplier.fromJson(<String, Object?>{...rows.first, 'isActive': false});
  }

  @override
  Future<SupplierStatementEntry> openingBalance(
    String supplierId,
    SupplierOpeningBalance write, {
    required String idempotencyKey,
  }) async {
    lastOpening = write;
    keys.add(idempotencyKey);
    final AppFailure? thrown = openingFailure;
    openingFailure = null;
    if (thrown != null) throw thrown;
    return SupplierStatementEntry.fromJson(
      entryBody(id: 'e-open', type: 'OPENING_BALANCE', amount: write.amount),
    );
  }

  @override
  Future<SupplierStatement> statement(String supplierId, {required String currency}) async {
    statementCalls++;
    lastStatementCurrency = currency;
    final AppFailure? thrown = statementFailure;
    if (thrown != null) throw thrown;
    return SupplierStatement.fromJson(<String, Object?>{
      'supplierId': supplierId,
      'supplierName': 'Damascus Steel',
      'currency': currency,
      'openingBalance': '1000.00',
      'entries': <Map<String, Object?>>[
        entryBody(id: 'e-1', type: 'INVOICE', amount: '500.00', sourceId: 'pi-1'),
        entryBody(id: 'e-2', type: 'PAYMENT', amount: '-250.00'),
      ],
      'closingBalance': '1250.00',
    });
  }
}

/// Mounts the procurement routes over the real session, theme and router, so a
/// permission gate or a `context.push` behaves as it does in the app.
/// The one item the purchase form's picker offers.
//
/// The real picker reads `GET /v1/items`; a test only needs one row to put a
/// line on the form.
final class FakePickerItems implements ItemsSource {
  @override
  Future<ItemPage> list({
    String? search,
    ItemType? type,
    String? categoryId,
    bool includeArchived = false,
    int limit = 20,
    int offset = 0,
  }) async {
    return ItemPage.fromJson(<String, Object?>{
      'items': <Map<String, Object?>>[
        <String, Object?>{
          'itemId': 'item-1',
          'sku': 'SKU-1',
          'name': 'Steel bar',
          'type': 'RAW_MATERIAL',
          'unitCode': 'KG',
          'isActive': true,
          'version': 1,
        },
      ],
      'total': 1,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Item> create(ItemWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<Item> update(
    String itemId,
    ItemWrite write, {
    required ItemIdentity baseline,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<Item> archive(String itemId, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<ItemImageUpload> uploadImage(
    Uint8List bytes,
    String contentType, {
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

/// Two accounts, one per currency, for the payment and pay forms.
final class FakeAccounts implements AccountsSource {
  @override
  Future<FinanceAccountPage> list({
    String? currency,
    FinanceAccountType? type,
    bool? isActive,
    int limit = 20,
    int offset = 0,
  }) async {
    final List<FinanceAccount> all = <FinanceAccount>[
      FinanceAccount.fromJson(<String, Object?>{
        'accountId': 'acc-1',
        'code': 'CASH-SYP',
        'name': 'Main cashbox',
        'type': 'CASH',
        'currency': 'SYP',
        'openingBalance': '1000000.00',
        'openingDate': '2026-01-01',
        'isActive': true,
        'isDefault': true,
        'balance': '1500000.00',
        'createdAt': '2026-01-01T09:00:00.000Z',
        'updatedAt': '2026-01-01T09:00:00.000Z',
      }),
      FinanceAccount.fromJson(<String, Object?>{
        'accountId': 'acc-2',
        'code': 'BANK-USD',
        'name': 'Bank in USD',
        'type': 'BANK',
        'currency': 'USD',
        'openingBalance': '100.00',
        'openingDate': '2026-01-01',
        'isActive': true,
        'isDefault': false,
        'balance': '250.00',
        'createdAt': '2026-01-01T09:00:00.000Z',
        'updatedAt': '2026-01-01T09:00:00.000Z',
      }),
    ];
    final List<FinanceAccount> matched = all
        .where(
          (account) =>
              (currency == null || account.currency == currency) &&
              (type == null || account.type == type) &&
              (isActive == null || account.isActive == isActive),
        )
        .toList();
    return FinanceAccountPage(
      accounts: matched.skip(offset).take(limit).toList(),
      total: matched.length,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<FinanceAccount> create(
    FinanceAccountCreateWrite write, {
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

/// The default payment source: no payments.
final class _NoPayments implements SupplierPaymentsSource {
  @override
  Future<SupplierPaymentPage> list({String? supplierId, int limit = 20, int offset = 0}) async {
    return const SupplierPaymentPage(payments: <SupplierPayment>[], total: 0, limit: 20, offset: 0);
  }

  @override
  Future<SupplierPayment> get(String paymentId) => throw UnimplementedError();

  @override
  Future<SupplierPayment> create(SupplierPaymentWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<SupplierPayment> voidPayment(
    String paymentId, {
    String? reason,
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

/// The default purchase source: no invoices, so an unrelated test cannot read
/// a document it never set up.
final class _NoPurchases implements PurchaseInvoicesSource {
  @override
  Future<PurchaseInvoicePage> list({String? supplierId, int limit = 20, int offset = 0}) async {
    return const PurchaseInvoicePage(invoices: <PurchaseInvoice>[], total: 0, limit: 20, offset: 0);
  }

  @override
  Future<PurchaseInvoice> get(String invoiceId) => throw UnimplementedError();

  @override
  Future<PurchaseInvoice> create(PurchaseInvoiceWrite write, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<PurchaseInvoice> update(
    String invoiceId,
    PurchaseInvoiceWrite write, {
    required int expectedVersion,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<PurchaseInvoice> confirm(String invoiceId, {required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<PurchaseInvoice> cancel(
    String invoiceId, {
    String? reason,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<PurchaseInvoice> retry(String invoiceId, {required String idempotencyKey}) =>
      throw UnimplementedError();
}

OfficialRates _procurementDefaultRates() => OfficialRates.fromJson(<String, Object?>{
  'baseCurrency': 'SYP',
  'rates': <Map<String, Object?>>[
    <String, Object?>{
      'currency': 'USD',
      'rate': '12500',
      'effectiveAt': '2026-01-01T00:00:00.000Z',
    },
  ],
});

final class _FakeExchangeRates implements ExchangeRatesSource {
  _FakeExchangeRates(this.rates);

  final OfficialRates rates;

  @override
  Future<OfficialRates> current() async => rates;
}

Future<GoRouter> pumpProcurement(
  WidgetTester tester, {
  String location = '/more/procurement',
  FakeSuppliers? suppliers,
  PurchaseInvoicesSource? purchases,
  SupplierPaymentsSource? payments,
  AccountsSource? accounts,
  OfficialRates? rates,
  SystemConfig? config,
  List<String> permissions = const <String>['procurement:read', 'procurement:write'],
  Size size = const Size(900, 2200),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();
  // The pending-submission tray stores every keyed posting on the device; a
  // test keeps that in the mock preferences instead of a plugin.
  SharedPreferences.setMockInitialValues(<String, Object>{});

  final GoRouter router = GoRouter(
    initialLocation: location,
    routes: <RouteBase>[
      GoRoute(
        path: '/more/procurement',
        builder: (context, state) => const SuppliersScreen(),
        routes: <RouteBase>[
          GoRoute(path: 'new', builder: (context, state) => const SupplierFormScreen()),
          GoRoute(
            path: 'invoices',
            builder: (context, state) =>
                PurchaseInvoicesScreen(supplierId: state.uri.queryParameters['supplierId']),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) =>
                    PurchaseInvoiceFormScreen(supplierId: state.uri.queryParameters['supplierId']),
              ),
              GoRoute(
                path: ':invoiceId',
                builder: (context, state) =>
                    PurchaseInvoiceDetailScreen(invoiceId: state.pathParameters['invoiceId']!),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) =>
                        PurchaseInvoiceFormScreen(invoiceId: state.pathParameters['invoiceId']),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: 'payments',
            builder: (context, state) =>
                SupplierPaymentsScreen(supplierId: state.uri.queryParameters['supplierId']),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => SupplierPaymentFormScreen(
                  supplierId: state.uri.queryParameters['supplierId'],
                  invoiceId: state.uri.queryParameters['invoiceId'],
                ),
              ),
              GoRoute(
                path: ':paymentId',
                builder: (context, state) =>
                    SupplierPaymentDetailScreen(paymentId: state.pathParameters['paymentId']!),
              ),
            ],
          ),
          GoRoute(
            path: ':supplierId',
            builder: (context, state) =>
                SupplierDetailScreen(supplierId: state.pathParameters['supplierId']!),
            routes: <RouteBase>[
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    SupplierFormScreen(supplierId: state.pathParameters['supplierId']),
              ),
              GoRoute(
                path: 'statement',
                builder: (context, state) => SupplierStatementScreen(
                  supplierId: state.pathParameters['supplierId']!,
                  initialCurrency: state.uri.queryParameters['currency'],
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authModuleProvider.overrideWithValue(module),
        suppliersRepositoryProvider.overrideWithValue(suppliers ?? FakeSuppliers()),
        purchaseInvoicesRepositoryProvider.overrideWith((ref) => purchases ?? _NoPurchases()),
        supplierPaymentsRepositoryProvider.overrideWith((ref) => payments ?? _NoPayments()),
        accountsRepositoryProvider.overrideWith((ref) => accounts ?? FakeAccounts()),
        itemsRepositoryProvider.overrideWithValue(FakePickerItems()),
        exchangeRatesRepositoryProvider.overrideWithValue(
          _FakeExchangeRates(rates ?? _procurementDefaultRates()),
        ),
        systemConfigProvider.overrideWith((ref) async => config ?? staffTestConfig()),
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
  return router;
}
