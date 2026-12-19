import 'package:bkdash_api_client/bkdash_api_client.dart' show Idempotency;
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/app/providers.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/data/adjustments_repository.dart';
import 'package:bkdash_staff/features/inventory/data/items_repository.dart';
import 'package:bkdash_staff/features/inventory/data/stock_repository.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/stock.dart';
import 'package:bkdash_staff/features/inventory/domain/stock_adjustment.dart';
import 'package:bkdash_staff/features/sales/application/customers_controller.dart';
import 'package:bkdash_staff/features/sales/application/invoices_controller.dart';
import 'package:bkdash_staff/features/sales/application/orders_controller.dart';
import 'package:bkdash_staff/features/sales/application/payments_controller.dart';
import 'package:bkdash_staff/features/sales/application/price_lists_controller.dart';
import 'package:bkdash_staff/features/sales/data/customers_repository.dart';
import 'package:bkdash_staff/features/sales/data/invoices_repository.dart';
import 'package:bkdash_staff/features/sales/data/orders_repository.dart';
import 'package:bkdash_staff/features/sales/data/payments_repository.dart';
import 'package:bkdash_staff/features/sales/data/price_lists_repository.dart';
import 'package:bkdash_staff/features/sales/domain/customer.dart';
import 'package:bkdash_staff/features/sales/domain/invoice.dart';
import 'package:bkdash_staff/features/sales/domain/payment.dart';
import 'package:bkdash_staff/features/sales/domain/price_list.dart';
import 'package:bkdash_staff/features/sales/domain/sales_order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/e2e_app.dart';
import 'support/e2e_environment.dart';

/// S9.4 — sales clerk day against staging:
/// customer → order → invoice → payment → cash sale, in the run's language.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'sales clerk creates a customer, sells on account, records payment and posts a cash sale',
    (WidgetTester tester) async {
      final E2EEnvironment env = E2EEnvironment.fromDefines();
      final E2EMailbox mailbox = E2EMailbox(baseUrl: env.mailboxUrl, token: env.mailboxToken);
      addTearDown(mailbox.close);

      final ProviderContainer container = await launchStaffE2EApp(
        tester,
        env,
        env.salesEmail,
        mailbox,
      );
      final AppLocalizations l10n = l10nOf(tester);
      expectLanguageDirection(tester, env);
      logStep('SALES', '${env.language.name} shell ready');

      final ItemsSource items = container.read(itemsRepositoryProvider);
      final Item item = await _findItem(items, 'GL-TANK-1000');
      await _ensureStock(env, container, mailbox, item);
      final PriceListDetail priceList = await _createPriceListWithTier(
        env,
        container,
        item.itemId,
        await _baseCurrency(container),
      );
      final String customerCode = 'EC${env.suffix}';
      final String customerName = 'E2E customer ${env.suffix}';
      final String orderNote = 'e2e-order-${env.suffix}';

      // Customer.
      await openTab(tester, Icons.point_of_sale_outlined);
      await waitForKey(tester, 'customer_new', timeout: const Duration(seconds: 60));
      await tapKey(tester, 'customer_new');
      await waitForKey(tester, 'customer_code');
      await enterKey(tester, 'customer_code', customerCode);
      await enterKey(tester, 'customer_name', customerName);
      await tapKey(tester, 'customer_save');
      await waitForKey(tester, 'customer_orders', timeout: const Duration(seconds: 60));

      final CustomersSource customers = container.read(customersRepositoryProvider);
      Customer? customer;
      await waitUntil(tester, () async {
        final CustomerPage page = await customers.list(search: customerCode, limit: 10);
        for (final Customer row in page.customers) {
          if (row.code == customerCode) {
            customer = row;
            return true;
          }
        }
        return false;
      }, description: 'the new customer record');
      Customer created = customer!;
      if (created.priceListId != priceList.list.priceListId) {
        created = await customers.update(
          created.customerId,
          CustomerWrite(
            code: created.code,
            type: created.type,
            name: created.name,
            contactName: created.contactName,
            phone: created.phone,
            email: created.email,
            address: created.address,
            city: created.city,
            priceListId: priceList.list.priceListId,
            creditLimitBase: created.creditLimitBase,
            paymentTermsDays: created.paymentTermsDays,
            taxNumber: created.taxNumber,
            notes: created.notes,
          ),
          idempotencyKey: Idempotency.newKey(),
        );
      }
      final String customerId = created.customerId;
      logStep('SALES', 'customer created');

      // Order.
      await tapKey(tester, 'customer_orders');
      await waitForKey(tester, 'order_new', timeout: const Duration(seconds: 60));
      await tapKey(tester, 'order_new');
      await waitForKey(tester, 'order_customer_search');
      await searchKey(tester, 'order_customer_search', customerCode);
      await waitForKey(tester, 'order_customer_$customerId');
      await tapKey(tester, 'order_customer_$customerId');
      await tapKey(tester, 'order_add_line');
      await waitForKey(tester, 'order_item_search');
      await searchKey(tester, 'order_item_search', item.sku);
      await waitForKey(tester, 'order_item_${item.itemId}');
      await tapKey(tester, 'order_item_${item.itemId}');
      await enterKey(tester, 'order_note', orderNote);
      await tapKey(tester, 'order_save');
      await scrollToKey(tester, 'order_confirm', timeout: const Duration(seconds: 90));

      final OrdersSource orders = container.read(ordersRepositoryProvider);
      String? orderId;
      await waitUntil(tester, () async {
        final OrderPage page = await orders.list(customerId: customerId, limit: 20);
        for (final row in page.orders) {
          if (row.customerNote == orderNote) {
            orderId = row.orderId;
            return true;
          }
        }
        return false;
      }, description: 'the created order');
      await tapKey(tester, 'order_confirm');
      await waitUntil(
        tester,
        () async => (await orders.get(orderId!)).status == OrderStatus.confirmed,
        description: 'the confirmed order',
      );
      await scrollToKey(tester, 'order_invoice', timeout: const Duration(seconds: 60));
      logStep('SALES', 'order confirmed');

      // Invoice from the order.
      await tapKey(tester, 'order_invoice');
      await scrollUntilFound(
        tester,
        find.textContaining(item.sku),
        timeout: const Duration(seconds: 60),
      );
      await scrollToKey(tester, 'invoice_save', timeout: const Duration(seconds: 60));
      await tapKey(tester, 'invoice_save');
      await scrollToKey(tester, 'invoice_confirm', timeout: const Duration(seconds: 90));

      final InvoicesSource invoices = container.read(invoicesRepositoryProvider);
      Invoice? invoice;
      await waitUntil(tester, () async {
        final InvoicePage page = await invoices.list(orderId: orderId, limit: 10);
        if (page.invoices.isEmpty) return false;
        invoice = page.invoices.first;
        return true;
      }, description: 'the invoice raised from the order');
      final String invoiceId = invoice!.invoiceId;
      await tapKey(tester, 'invoice_confirm');
      await waitUntil(
        tester,
        () async {
          final Invoice current = await invoices.get(invoiceId);
          return current.status == InvoiceStatus.confirmed ||
              current.status == InvoiceStatus.rejected ||
              current.status == InvoiceStatus.cancelled;
        },
        timeout: const Duration(seconds: 120),
        description: 'the invoice confirm saga result',
      );
      final Invoice confirmedInvoice = await invoices.get(invoiceId);
      expect(
        confirmedInvoice.status,
        InvoiceStatus.confirmed,
        reason: confirmedInvoice.stockError ?? 'the invoice confirm did not complete',
      );
      expect(confirmedInvoice.total, isNotEmpty);
      logStep('SALES', 'invoice confirmed');

      // Payment receipt.
      await openTab(tester, Icons.point_of_sale_outlined);
      await waitForKey(tester, 'customer_new', timeout: const Duration(seconds: 60));
      await tapKey(tester, 'sales_more');
      await waitFor(tester, find.text(l10n.payments_title));
      await tapFinder(tester, find.text(l10n.payments_title).last);
      await waitForKey(tester, 'payment_new', timeout: const Duration(seconds: 60));
      await tapKey(tester, 'payment_new');
      await waitForKey(tester, 'payment_customer_search');
      await searchKey(tester, 'payment_customer_search', customerCode);
      await waitForKey(tester, 'payment_customer_$customerId');
      await tapKey(tester, 'payment_customer_$customerId');
      await enterKey(tester, 'payment_tender_amount', confirmedInvoice.total);
      await tapKey(tester, 'payment_save');
      await scrollToKey(tester, 'payment_open_receipt', timeout: const Duration(seconds: 90));

      final PaymentsSource payments = container.read(paymentsRepositoryProvider);
      await waitUntil(tester, () async {
        final PaymentPage page = await payments.list(limit: 20);
        for (final Payment payment in page.payments) {
          if (payment.customerId == customerId &&
              payment.allocations.any((PaymentAllocation a) => a.invoiceId == invoiceId)) {
            return true;
          }
        }
        return false;
      }, description: 'the payment allocated to the invoice');
      logStep('SALES', 'payment recorded');

      // Cash sale.
      await openTab(tester, Icons.point_of_sale_outlined);
      await waitForKey(tester, 'customer_new', timeout: const Duration(seconds: 60));
      await tapKey(tester, 'sales_more');
      await waitFor(tester, find.text(l10n.cashSale_title));
      await tapFinder(tester, find.text(l10n.cashSale_title).last);
      await waitForKey(tester, 'cash_sale_customer_search', timeout: const Duration(seconds: 60));
      await searchKey(tester, 'cash_sale_customer_search', customerCode);
      await waitForKey(tester, 'cash_sale_customer_$customerId');
      await tapKey(tester, 'cash_sale_customer_$customerId');
      await waitForKey(tester, 'cash_sale_item_search');
      await searchKey(tester, 'cash_sale_item_search', item.sku);
      await waitForKey(tester, 'cash_sale_item_${item.itemId}');
      await tapKey(tester, 'cash_sale_item_${item.itemId}');

      final UnitPrice unitPrice = priceList
          .priceAt(item.itemId, confirmedInvoice.currency, Quantity.parse('1'))!
          .unitPrice;
      final String tender = (Decimal.parse(unitPrice.toApiString()) * Decimal.parse('10'))
          .toString();
      await enterKey(tester, 'cash_sale_tender_amount', tender);
      await tapKey(tester, 'cash_sale_confirm');
      await scrollToKey(tester, 'cash_sale_receipt', timeout: const Duration(seconds: 90));

      await waitUntil(tester, () async {
        final InvoicePage page = await invoices.list(customerId: customerId, limit: 20);
        return page.invoices.any(
          (Invoice row) =>
              row.orderId == null &&
              row.status == InvoiceStatus.confirmed &&
              row.invoiceId != invoiceId,
        );
      }, description: 'the posted cash sale invoice');
      logStep('SALES', 'cash sale posted');
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}

/// The shelf must cover this run's unit. An earlier leg that stopped after an
/// order confirm leaves that order's reservation on the seeded item, and the
/// stocktake journey resets the count to one; the warehouse account tops the
/// item up with a stocktake count when the quick check is short.
Future<void> _ensureStock(
  E2EEnvironment env,
  ProviderContainer container,
  E2EMailbox mailbox,
  Item item,
) async {
  final StockSource stock = container.read(stockRepositoryProvider);
  final AvailabilityResult check = await stock.availability(<AvailabilityRequestLine>[
    AvailabilityRequestLine(itemId: item.itemId, quantity: Quantity.parse('1')),
  ]);
  if (check.allSufficient) return;

  final warehouse = await signInStaffModule(env, env.warehouseEmail, mailbox);
  final AdjustmentsSource warehouseAdjustments = AdjustmentsRepository(warehouse.http.dio);
  final Quantity onHand = check.lines.isEmpty ? Quantity(Decimal.zero) : check.lines.first.onHand;
  final Quantity counted = Quantity(onHand.value + Decimal.parse('2'));
  final StockAdjustment draft = await warehouseAdjustments.create(
    AdjustmentCreate(
      type: AdjustmentType.stocktake,
      businessDate: BusinessDate.fromDateTime(container.read(clockProvider).now()),
      reason: 'E2E sales fixture top-up ${env.suffix}',
      lines: <AdjustmentLineWrite>[
        AdjustmentLineWrite(itemId: item.itemId, lineNo: 1, countedQty: counted),
      ],
    ),
    idempotencyKey: Idempotency.newKey(),
  );
  await warehouseAdjustments.confirm(draft.adjustmentId, idempotencyKey: Idempotency.newKey());
  logStep('SALES', 'stock topped up for ${item.sku}');
}

Future<Item> _findItem(ItemsSource items, String sku) async {
  final ItemPage page = await items.list(search: sku, limit: 20);
  for (final Item item in page.items) {
    if (item.sku == sku) return item;
  }
  throw StateError('the staging catalogue has no seeded item $sku');
}

Future<String> _baseCurrency(ProviderContainer container) async {
  final cfg = await container.read(authStackProvider).http.api.config.configControllerGet();
  return cfg.baseCurrency;
}

/// Creates a run-owned price list and puts the one tier on it the journey needs.
/// The seeded `GL-RETAIL` list is never read for pricing or written to.
Future<PriceListDetail> _createPriceListWithTier(
  E2EEnvironment env,
  ProviderContainer container,
  String itemId,
  String currency,
) async {
  final PriceListsSource source = container.read(priceListsRepositoryProvider);
  final PriceListDetail created = await source.create(
    code: 'E2E${env.suffix}',
    name: 'E2E price list ${env.suffix}',
    isDefault: false,
    isActive: true,
    idempotencyKey: Idempotency.newKey(),
  );
  return source.upsertItems(created.list.priceListId, <PriceListItemInput>[
    PriceListItemInput(
      itemId: itemId,
      currency: currency,
      minQty: Quantity.parse('1'),
      unitPrice: UnitPrice.parse('1000', currency),
    ),
  ], idempotencyKey: Idempotency.newKey());
}
