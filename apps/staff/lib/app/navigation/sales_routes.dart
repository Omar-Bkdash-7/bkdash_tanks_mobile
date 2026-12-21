import 'package:go_router/go_router.dart';

import '../../features/privacy/presentation/sensitive_screen.dart';
import '../../features/sales/domain/customer.dart';
import '../../features/sales/presentation/cash_sale_screen.dart';
import '../../features/sales/presentation/customer_detail_screen.dart';
import '../../features/sales/presentation/customer_form_screen.dart';
import '../../features/sales/presentation/customer_statement_screen.dart';
import '../../features/sales/presentation/customers_screen.dart';
import '../../features/sales/presentation/invoice_detail_screen.dart';
import '../../features/sales/presentation/invoice_form_screen.dart';
import '../../features/sales/presentation/invoices_screen.dart';
import '../../features/sales/presentation/order_detail_screen.dart';
import '../../features/sales/presentation/order_form_screen.dart';
import '../../features/sales/presentation/orders_screen.dart';
import '../../features/sales/presentation/payment_detail_screen.dart';
import '../../features/sales/presentation/payment_form_screen.dart';
import '../../features/sales/presentation/payments_screen.dart';
import '../../features/sales/presentation/price_list_detail_screen.dart';
import '../../features/sales/presentation/price_lists_screen.dart';
import '../../features/sales/presentation/return_detail_screen.dart';
import '../../features/sales/presentation/return_form_screen.dart';
import '../../features/sales/presentation/returns_screen.dart';
import '../routes.dart';

/// The sales branch: customers open the tab, with orders, invoices, payments,
/// the counter sale, returns and price lists nested under it.
StatefulShellBranch salesBranch() => StatefulShellBranch(
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.sales,
      builder: (context, state) => CustomersScreen(
        initialStatus: CustomerStatus.tryParse(state.uri.queryParameters['status']),
        initialType: CustomerType.tryParse(state.uri.queryParameters['type']),
      ),
      routes: <RouteBase>[
        // The create form is a static segment, so it must come before
        // the `:customerId` route that would otherwise swallow it.
        GoRoute(path: 'customers/new', builder: (context, state) => const CustomerFormScreen()),
        GoRoute(
          path: 'customers/:customerId',
          builder: (context, state) =>
              CustomerDetailScreen(customerId: state.pathParameters['customerId']!),
          routes: <RouteBase>[
            GoRoute(
              path: 'statement',
              builder: (context, state) => SensitiveScreen(
                child: CustomerStatementScreen(
                  customerId: state.pathParameters['customerId']!,
                  initialCurrency: state.uri.queryParameters['currency'],
                ),
              ),
            ),
          ],
        ),
        GoRoute(
          path: 'customers/:customerId/edit',
          builder: (context, state) =>
              CustomerFormScreen(customerId: state.pathParameters['customerId']!),
        ),
        GoRoute(
          path: 'orders',
          builder: (context, state) =>
              OrdersScreen(customerId: state.uri.queryParameters['customerId']),
          routes: <RouteBase>[
            GoRoute(path: 'new', builder: (context, state) => const OrderFormScreen()),
            GoRoute(
              path: ':orderId',
              builder: (context, state) =>
                  OrderDetailScreen(orderId: state.pathParameters['orderId']!),
            ),
          ],
        ),
        GoRoute(
          path: 'invoices',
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
        GoRoute(
          path: 'payments',
          builder: (context, state) => const SensitiveScreen(child: PaymentsScreen()),
          routes: <RouteBase>[
            GoRoute(
              path: 'new',
              builder: (context, state) => const SensitiveScreen(child: PaymentFormScreen()),
            ),
            GoRoute(
              path: ':paymentId',
              builder: (context, state) => SensitiveScreen(
                child: PaymentDetailScreen(paymentId: state.pathParameters['paymentId']!),
              ),
            ),
          ],
        ),
        GoRoute(
          path: 'cash-sale',
          builder: (context, state) => const SensitiveScreen(child: CashSaleScreen()),
        ),
        GoRoute(
          path: 'returns',
          builder: (context, state) => ReturnsScreen(
            invoiceId: state.uri.queryParameters['invoiceId'],
            customerId: state.uri.queryParameters['customerId'],
          ),
          routes: <RouteBase>[
            GoRoute(
              path: 'new',
              builder: (context, state) =>
                  ReturnFormScreen(invoiceId: state.uri.queryParameters['invoiceId']),
            ),
            GoRoute(
              path: ':returnId',
              builder: (context, state) =>
                  ReturnDetailScreen(returnId: state.pathParameters['returnId']!),
            ),
          ],
        ),
        GoRoute(path: 'price-lists', builder: (context, state) => const PriceListsScreen()),
        GoRoute(
          path: 'price-lists/:priceListId',
          builder: (context, state) =>
              PriceListDetailScreen(priceListId: state.pathParameters['priceListId']!),
        ),
      ],
    ),
  ],
);
