import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_staff/app/bootstrap.dart';
import 'package:bkdash_staff/features/sales/application/customers_controller.dart';
import 'package:bkdash_staff/features/sales/application/invoices_controller.dart';
import 'package:bkdash_staff/features/sales/application/price_lists_controller.dart';
import 'package:bkdash_staff/features/sales/data/catalogue_repository.dart';
import 'package:bkdash_staff/features/sales/data/customers_repository.dart';
import 'package:bkdash_staff/features/sales/data/exchange_rates_repository.dart';
import 'package:bkdash_staff/features/sales/data/invoices_repository.dart';
import 'package:bkdash_staff/features/sales/domain/catalogue_item.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/domain/invoice.dart';
import 'package:bkdash_staff/features/sales/presentation/invoice_detail_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/invoice_form_screen.dart';
import 'package:bkdash_staff/features/sales/presentation/invoices_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/staff_harness.dart';

Map<String, Object?> invoiceBody({
  String id = 'inv-1',
  String no = 'INV-1',
  String status = 'DRAFT',
  String payment = 'UNPAID',
  String? orderId,
}) => <String, Object?>{
  'invoiceId': id,
  'invoiceNo': no,
  'orderId': orderId,
  'customerId': 'c-1',
  'customerName': 'ACME Trading',
  'customerPhone': '0912345678',
  'status': status,
  'paymentStatus': payment,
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
  'subtotal': '72000',
  'discountAmount': '0',
  'taxAmount': '0',
  'total': '72000',
  'totalBase': '72000',
  'cogsBase': null,
  'paidAmount': '0',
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
      'quantity': '12',
      'unitPrice': '6000',
      'discountAmount': '0',
      'lineTotal': '72000',
      'unitCostBase': null,
      'returnedQty': '0',
    },
  ],
};

final class _FakeInvoices implements InvoicesSource {
  _FakeInvoices({List<Map<String, Object?>>? rows})
    : rows = rows ?? <Map<String, Object?>>[invoiceBody()];

  final List<Map<String, Object?>> rows;

  InvoiceDraft? lastDraft;
  final List<String> keys = <String>[];
  InvoiceStatus? lastStatus;
  InvoicePaymentStatus? lastPayment;
  String? lastOrderId;
  int calls = 0;

  @override
  Future<InvoicePage> list({
    String? search,
    InvoiceStatus? status,
    InvoicePaymentStatus? paymentStatus,
    String? customerId,
    String? orderId,
    int limit = 20,
    int offset = 0,
  }) async {
    calls++;
    lastStatus = status;
    lastPayment = paymentStatus;
    lastOrderId = orderId;
    return InvoicePage.fromJson(<String, Object?>{
      'invoices': rows.skip(offset).take(limit).toList(),
      'total': rows.length,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Invoice> get(String invoiceId) async => Invoice.fromJson(rows.first);

  @override
  Future<Invoice> create(InvoiceDraft draft, {required String idempotencyKey}) async {
    lastDraft = draft;
    keys.add(idempotencyKey);
    return Invoice.fromJson(rows.first);
  }
}

final class _FakeRates implements ExchangeRatesSource {
  const _FakeRates();

  @override
  Future<OfficialRates> current() async => OfficialRates.fromJson(<String, Object?>{
    'baseCurrency': 'SYP',
    'rates': <Object?>[
      <String, Object?>{'currency': 'USD', 'rate': '12500', 'effectiveAt': '2026-01-01T00:00:00Z'},
    ],
  });
}

final class _FakeCustomers implements CustomersSource {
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
    return CustomerPage.fromJson(<String, Object?>{
      'customers': <Object?>[
        <String, Object?>{
          'customerId': 'c-1',
          'code': 'C-1',
          'type': 'WHOLESALE',
          'status': 'ACTIVE',
          'name': 'ACME Trading',
          'contactName': null,
          'phone': null,
          'email': null,
          'address': null,
          'city': null,
          'userId': null,
          'priceListId': null,
          'creditLimitBase': null,
          'paymentTermsDays': null,
          'taxNumber': null,
          'mergedIntoId': null,
          'notes': null,
        },
      ],
      'total': 1,
      'limit': limit,
      'offset': offset,
    });
  }

  @override
  Future<Customer> get(String customerId) async => throw UnimplementedError();
}

final class _FakeCatalogue implements CatalogueSource {
  @override
  Future<CataloguePage> list({String? search, int limit = 50, int offset = 0}) async {
    return CataloguePage.fromJson(<String, Object?>{
      'items': <Object?>[
        <String, Object?>{
          'itemId': 'i-1',
          'sku': 'CEM-1',
          'name': 'Cement',
          'unitCode': 'bag',
          'isActive': true,
        },
      ],
      'total': 1,
      'limit': limit,
      'offset': offset,
    });
  }
}

Future<void> _pump(
  WidgetTester tester,
  _FakeInvoices source, {
  String initialLocation = '/sales/invoices',
  List<String> permissions = const <String>['sales:read', 'sales:write'],
}) async {
  final AuthModule module = staffAuthModule(session: staffSession(permissions: permissions));
  addTearDown(module.dispose);
  await module.controller.restore();

  final GoRouter router = GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/sales/invoices',
        builder: (context, state) => InvoicesScreen(
          customerId: state.uri.queryParameters['customerId'],
          orderId: state.uri.queryParameters['orderId'],
        ),
        routes: <RouteBase>[
          GoRoute(
            path: 'new',
            builder: (context, state) =>
                InvoiceFormScreen(orderId: state.uri.queryParameters['orderId']),
          ),
          GoRoute(
            path: ':invoiceId',
            builder: (context, state) =>
                InvoiceDetailScreen(invoiceId: state.pathParameters['invoiceId']!),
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
        invoicesRepositoryProvider.overrideWithValue(source),
        exchangeRatesRepositoryProvider.overrideWithValue(const _FakeRates()),
        customersRepositoryProvider.overrideWithValue(_FakeCustomers()),
        catalogueRepositoryProvider.overrideWithValue(_FakeCatalogue()),
        systemConfigProvider.overrideWith((ref) async => staffTestConfig()),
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

void main() {
  group('Invoice', () {
    test('reads the contract row and keeps the order link', () {
      final Invoice invoice = Invoice.fromJson(invoiceBody(orderId: 'o-1'));

      expect(invoice.invoiceNo, 'INV-1');
      expect(invoice.status, InvoiceStatus.draft);
      expect(invoice.paymentStatus, InvoicePaymentStatus.unpaid);
      expect(invoice.orderId, 'o-1');
      expect(invoice.lines.single.quantity.toApiString(), '12');
      expect(invoice.isDraft, isTrue);
    });

    test('an unknown status fails loudly', () {
      expect(() => Invoice.fromJson(invoiceBody(status: 'PAID')), throwsFormatException);
    });
  });

  group('InvoicesController', () {
    test('the chips become one request with the status and the payment', () async {
      final _FakeInvoices source = _FakeInvoices();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[invoicesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(invoicesControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(invoicesControllerProvider.notifier).applyFilters(<String>{
        'status:CONFIRMED',
        'payment:UNPAID',
      });
      await Future<void>.delayed(Duration.zero);

      expect(source.lastStatus, InvoiceStatus.confirmed);
      expect(source.lastPayment, InvoicePaymentStatus.unpaid);
    });

    test('an order link narrows the first read', () async {
      final _FakeInvoices source = _FakeInvoices();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[invoicesRepositoryProvider.overrideWithValue(source)],
      );
      addTearDown(container.dispose);
      container.listen(invoicesControllerProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);

      container.read(invoicesControllerProvider.notifier).applyScope(orderId: 'o-9');
      await Future<void>.delayed(Duration.zero);

      expect(source.lastOrderId, 'o-9');
    });
  });

  group('InvoicesScreen', () {
    testWidgets('lists an invoice and opens its totals', (tester) async {
      await _pump(tester, _FakeInvoices());

      expect(find.text('INV-1'), findsOneWidget);
      expect(find.textContaining('ACME Trading'), findsOneWidget);

      await tester.tap(find.text('INV-1'));
      await tester.pumpAndSettle();

      expect(find.text('SYP 72000'), findsWidgets);
      expect(find.text('Draft'), findsWidgets);
    });
  });

  group('InvoiceFormScreen', () {
    testWidgets('a direct invoice sends the lines without a price', (tester) async {
      final _FakeInvoices source = _FakeInvoices();
      await _pump(tester, source, initialLocation: '/sales/invoices/new');

      await tester.enterText(find.byKey(const Key('invoice_customer_search')), 'ACME');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_customer_c-1')));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_add_line')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(find.byKey(const Key('invoice_add_line')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('order_item_search')), 'CEM');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('order_item_i-1')));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_save')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_save')));
      await tester.pumpAndSettle();

      expect(source.lastDraft?.customerId, 'c-1');
      expect(source.lastDraft?.lines.single.itemId, 'i-1');
      expect(source.lastDraft?.lines.single.unitPrice, isNull);
      expect(source.keys, hasLength(1));
    });

    testWidgets('a manual price without a reason is not sent', (tester) async {
      final _FakeInvoices source = _FakeInvoices();
      await _pump(
        tester,
        source,
        initialLocation: '/sales/invoices/new',
        permissions: const <String>['sales:read', 'sales:write', 'sales:override-price'],
      );

      await tester.enterText(find.byKey(const Key('invoice_customer_search')), 'ACME');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_customer_c-1')));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_add_line')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(find.byKey(const Key('invoice_add_line')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('order_item_search')), 'CEM');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('order_item_i-1')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('invoice_price_i-1')), '5500');
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.byKey(const Key('invoice_save')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('invoice_save')));
      await tester.pumpAndSettle();

      expect(source.lastDraft, isNull);
      expect(find.text('Write the reason for the manual price'), findsOneWidget);
    });
  });
}
