import 'package:bkdash_auth/bkdash_auth.dart';
import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/admin/domain/staff_user.dart';
import '../features/admin/presentation/user_form_screen.dart';
import '../features/admin/presentation/user_permissions_screen.dart';
import '../features/admin/presentation/users_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/otp_screen.dart';
import '../features/auth/presentation/staff_only_screen.dart';
import '../features/document_kit/presentation/document_kit_screen.dart';
import '../features/finance/presentation/account_form_screen.dart';
import '../features/finance/presentation/accounts_screen.dart';
import '../features/finance/presentation/expense_detail_screen.dart';
import '../features/finance/presentation/expense_form_screen.dart';
import '../features/finance/presentation/expenses_screen.dart';
import '../features/finance/presentation/financial_reports_screen.dart';
import '../features/finance/presentation/rate_form_screen.dart';
import '../features/finance/presentation/rates_screen.dart';
import '../features/finance/presentation/transfer_detail_screen.dart';
import '../features/finance/presentation/transfer_form_screen.dart';
import '../features/finance/presentation/transfers_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/hr/presentation/adjustment_form_screen.dart';
import '../features/hr/presentation/adjustments_screen.dart';
import '../features/hr/presentation/attendance_screen.dart';
import '../features/hr/presentation/payroll_period_detail_screen.dart';
import '../features/hr/presentation/payroll_period_form_screen.dart';
import '../features/hr/presentation/payroll_periods_screen.dart';
import '../features/hr/presentation/worker_detail_screen.dart';
import '../features/hr/presentation/worker_form_screen.dart';
import '../features/hr/presentation/workers_screen.dart';
import '../features/inventory/domain/item.dart';
import '../features/inventory/domain/stock.dart';
import '../features/inventory/presentation/adjustment_detail_screen.dart';
import '../features/inventory/presentation/adjustments_screen.dart';
import '../features/inventory/presentation/availability_screen.dart';
import '../features/inventory/presentation/balances_screen.dart';
import '../features/inventory/presentation/categories_screen.dart';
import '../features/inventory/presentation/item_detail_screen.dart';
import '../features/inventory/presentation/item_form_screen.dart';
import '../features/inventory/presentation/items_screen.dart';
import '../features/inventory/presentation/ledger_screen.dart';
import '../features/inventory/presentation/stocktake_screen.dart';
import '../features/navigation/presentation/more_screen.dart';
import '../features/navigation/presentation/not_allowed_screen.dart';
import '../features/navigation/presentation/staff_shell.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/pending/presentation/pending_submissions_screen.dart';
import '../features/permissions/application/permissions_controller.dart';
import '../features/preferences/application/preferences_controller.dart';
import '../features/preferences/presentation/settings_screen.dart';
import '../features/privacy/presentation/sensitive_screen.dart';
import '../features/procurement/presentation/purchase_invoice_detail_screen.dart';
import '../features/procurement/presentation/purchase_invoice_form_screen.dart';
import '../features/procurement/presentation/purchase_invoices_screen.dart';
import '../features/procurement/presentation/supplier_detail_screen.dart';
import '../features/procurement/presentation/supplier_form_screen.dart';
import '../features/procurement/presentation/supplier_payment_detail_screen.dart';
import '../features/procurement/presentation/supplier_payment_form_screen.dart';
import '../features/procurement/presentation/supplier_payments_screen.dart';
import '../features/procurement/presentation/supplier_statement_screen.dart';
import '../features/procurement/presentation/suppliers_screen.dart';
import '../features/production/presentation/bom_detail_screen.dart';
import '../features/production/presentation/bom_form_screen.dart';
import '../features/production/presentation/boms_screen.dart';
import '../features/production/presentation/equipment_detail_screen.dart';
import '../features/production/presentation/equipment_form_screen.dart';
import '../features/production/presentation/equipment_screen.dart';
import '../features/production/presentation/fuel_detail_screen.dart';
import '../features/production/presentation/fuel_form_screen.dart';
import '../features/production/presentation/fuel_screen.dart';
import '../features/production/presentation/reports_screen.dart';
import '../features/production/presentation/run_detail_screen.dart';
import '../features/production/presentation/run_plan_screen.dart';
import '../features/production/presentation/runs_screen.dart';
import '../features/sales/domain/customer.dart';
import '../features/sales/presentation/cash_sale_screen.dart';
import '../features/sales/presentation/customer_detail_screen.dart';
import '../features/sales/presentation/customer_form_screen.dart';
import '../features/sales/presentation/customer_statement_screen.dart';
import '../features/sales/presentation/customers_screen.dart';
import '../features/sales/presentation/invoice_detail_screen.dart';
import '../features/sales/presentation/invoice_form_screen.dart';
import '../features/sales/presentation/invoices_screen.dart';
import '../features/sales/presentation/order_detail_screen.dart';
import '../features/sales/presentation/order_form_screen.dart';
import '../features/sales/presentation/orders_screen.dart';
import '../features/sales/presentation/payment_detail_screen.dart';
import '../features/sales/presentation/payment_form_screen.dart';
import '../features/sales/presentation/payments_screen.dart';
import '../features/sales/presentation/price_list_detail_screen.dart';
import '../features/sales/presentation/price_lists_screen.dart';
import '../features/sales/presentation/return_detail_screen.dart';
import '../features/sales/presentation/return_form_screen.dart';
import '../features/sales/presentation/returns_screen.dart';
import '../features/startup/presentation/splash_screen.dart';
import '../features/startup/presentation/startup_error_screen.dart';
import '../features/startup/presentation/update_required_screen.dart';
import 'bootstrap.dart';
import 'navigation/route_redirect.dart';
import 'routes.dart';

/// The one router of the app.
///
/// The redirect is the navigation map as code: bootstrap first (splash, startup
/// failure, hard update), then onboarding or sign-in, then the staff role, and
/// finally the permission-guarded shell. The decision itself lives in
/// [redirectFor], a pure function, so the table can be tested without a router;
/// this provider only computes the current [StaffRouteStage] and keeps the
/// router refreshing when one of its inputs changes.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(bootstrapProvider, (_, _) => refresh.ping());
  ref.listen(sessionStateProvider, (_, _) => refresh.ping());
  ref.listen(permissionsProvider, (_, _) => refresh.ping());
  ref.listen(preferencesProvider, (_, _) => refresh.ping());
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final stage = _stage(ref);
      final location = state.matchedLocation;
      final carried = AppRoutes.intendedTarget(state.uri.queryParameters['from']);
      final intended = carried ?? _requestedTarget(state, location);
      return redirectFor(
        stage: stage,
        location: location,
        intended: intended,
        carried: carried,
        permissions: ref.read(permissionsProvider),
      );
    },
    errorBuilder: (context, state) => const _UnknownRouteScreen(),
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.startupError,
        builder: (context, state) => const StartupErrorScreen(),
      ),
      GoRoute(path: AppRoutes.update, builder: (context, state) => const UpdateRequiredScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: AppRoutes.otp, builder: (context, state) => const OtpScreen()),
      GoRoute(path: AppRoutes.notAllowed, builder: (context, state) => const NotAllowedScreen()),
      GoRoute(path: AppRoutes.wrongApp, builder: (context, state) => const StaffOnlyScreen()),
      GoRoute(path: AppRoutes.settings, builder: (context, state) => const SettingsScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => StaffShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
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
                  GoRoute(
                    path: 'customers/new',
                    builder: (context, state) => const CustomerFormScreen(),
                  ),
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
                        builder: (context, state) =>
                            const SensitiveScreen(child: PaymentFormScreen()),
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
                  GoRoute(
                    path: 'price-lists',
                    builder: (context, state) => const PriceListsScreen(),
                  ),
                  GoRoute(
                    path: 'price-lists/:priceListId',
                    builder: (context, state) =>
                        PriceListDetailScreen(priceListId: state.pathParameters['priceListId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.inventory,
                builder: (context, state) => state.uri.queryParameters['action'] == 'stock-check'
                    ? const AvailabilityScreen()
                    : ItemsScreen(
                        initialType: ItemType.tryParse(state.uri.queryParameters['type']),
                        initialCategoryId: state.uri.queryParameters['categoryId'],
                      ),
                routes: <RouteBase>[
                  // The static segments come before the `:itemId` route that
                  // would otherwise swallow them.
                  GoRoute(path: 'items/new', builder: (context, state) => const ItemFormScreen()),
                  GoRoute(
                    path: 'items/:itemId',
                    builder: (context, state) => ItemDetailScreen(
                      itemId: state.pathParameters['itemId']!,
                      item: state.extra is Item ? state.extra! as Item : null,
                      row: state.extra is StockBalance ? state.extra! as StockBalance : null,
                    ),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => ItemFormScreen(
                          itemId: state.pathParameters['itemId']!,
                          initialRow: state.extra is StockBalance
                              ? state.extra! as StockBalance
                              : null,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(path: 'balances', builder: (context, state) => const BalancesScreen()),
                  GoRoute(
                    path: 'ledger',
                    builder: (context, state) =>
                        LedgerScreen(initialItemId: state.uri.queryParameters['itemId']),
                  ),
                  GoRoute(
                    path: 'availability',
                    builder: (context, state) => const AvailabilityScreen(),
                  ),
                  GoRoute(
                    path: 'categories',
                    builder: (context, state) => const CategoriesScreen(),
                  ),
                  GoRoute(
                    path: 'stocktakes',
                    builder: (context, state) => const AdjustmentsScreen(),
                    routes: <RouteBase>[
                      GoRoute(path: 'new', builder: (context, state) => const StocktakeScreen()),
                      GoRoute(
                        path: ':adjustmentId',
                        builder: (context, state) => AdjustmentDetailScreen(
                          adjustmentId: state.pathParameters['adjustmentId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.production,
                builder: (context, state) => const EquipmentScreen(),
                routes: <RouteBase>[
                  // The static segment comes before the `:equipmentId` route
                  // that would otherwise swallow it.
                  GoRoute(path: 'new', builder: (context, state) => const EquipmentFormScreen()),
                  GoRoute(
                    path: 'boms',
                    builder: (context, state) => const BomsScreen(),
                    routes: <RouteBase>[
                      GoRoute(path: 'new', builder: (context, state) => const BomFormScreen()),
                      GoRoute(
                        path: ':bomId',
                        builder: (context, state) =>
                            BomDetailScreen(bomId: state.pathParameters['bomId']!),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'edit',
                            builder: (context, state) =>
                                BomFormScreen(bomId: state.pathParameters['bomId']),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'runs',
                    builder: (context, state) => const RunsScreen(),
                    routes: <RouteBase>[
                      GoRoute(path: 'new', builder: (context, state) => const RunPlanScreen()),
                      GoRoute(
                        path: ':runId',
                        builder: (context, state) =>
                            RunDetailScreen(runId: state.pathParameters['runId']!),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'fuel',
                    builder: (context, state) =>
                        FuelScreen(equipmentId: state.uri.queryParameters['equipmentId']),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'new',
                        builder: (context, state) =>
                            FuelFormScreen(equipmentId: state.uri.queryParameters['equipmentId']),
                      ),
                      GoRoute(
                        path: ':usageId',
                        builder: (context, state) =>
                            FuelDetailScreen(usageId: state.pathParameters['usageId']!),
                      ),
                    ],
                  ),
                  GoRoute(path: 'reports', builder: (context, state) => const ReportsScreen()),
                  GoRoute(
                    path: ':equipmentId',
                    builder: (context, state) =>
                        EquipmentDetailScreen(equipmentId: state.pathParameters['equipmentId']!),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) =>
                            EquipmentFormScreen(equipmentId: state.pathParameters['equipmentId']),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => const MoreScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'procurement',
                    builder: (context, state) => const SuppliersScreen(),
                    routes: <RouteBase>[
                      // The static segments come before the `:supplierId` route
                      // that would otherwise swallow them.
                      GoRoute(path: 'new', builder: (context, state) => const SupplierFormScreen()),
                      GoRoute(
                        path: 'invoices',
                        builder: (context, state) => PurchaseInvoicesScreen(
                          supplierId: state.uri.queryParameters['supplierId'],
                        ),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'new',
                            builder: (context, state) => PurchaseInvoiceFormScreen(
                              supplierId: state.uri.queryParameters['supplierId'],
                            ),
                          ),
                          GoRoute(
                            path: ':invoiceId',
                            builder: (context, state) => PurchaseInvoiceDetailScreen(
                              invoiceId: state.pathParameters['invoiceId']!,
                            ),
                            routes: <RouteBase>[
                              GoRoute(
                                path: 'edit',
                                builder: (context, state) => PurchaseInvoiceFormScreen(
                                  invoiceId: state.pathParameters['invoiceId'],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'payments',
                        builder: (context, state) => SensitiveScreen(
                          child: SupplierPaymentsScreen(
                            supplierId: state.uri.queryParameters['supplierId'],
                          ),
                        ),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'new',
                            builder: (context, state) => SensitiveScreen(
                              child: SupplierPaymentFormScreen(
                                supplierId: state.uri.queryParameters['supplierId'],
                                invoiceId: state.uri.queryParameters['invoiceId'],
                              ),
                            ),
                          ),
                          GoRoute(
                            path: ':paymentId',
                            builder: (context, state) => SensitiveScreen(
                              child: SupplierPaymentDetailScreen(
                                paymentId: state.pathParameters['paymentId']!,
                              ),
                            ),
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
                            builder: (context, state) => SensitiveScreen(
                              child: SupplierStatementScreen(
                                supplierId: state.pathParameters['supplierId']!,
                                initialCurrency: state.uri.queryParameters['currency'],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'hr',
                    // Salary data is sensitive: every HR screen carries the
                    // screen-privacy flag, and the quick action opens the
                    // roll-call straight away (S7.2).
                    builder: (context, state) => state.uri.queryParameters['action'] == 'attendance'
                        ? const SensitiveScreen(child: AttendanceScreen())
                        : const SensitiveScreen(child: WorkersScreen()),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'workers/new',
                        builder: (context, state) =>
                            const SensitiveScreen(child: WorkerFormScreen()),
                      ),
                      GoRoute(
                        path: 'workers/:workerId',
                        builder: (context, state) => SensitiveScreen(
                          child: WorkerDetailScreen(workerId: state.pathParameters['workerId']!),
                        ),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'edit',
                            builder: (context, state) => SensitiveScreen(
                              child: WorkerFormScreen(workerId: state.pathParameters['workerId']!),
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'attendance',
                        builder: (context, state) =>
                            const SensitiveScreen(child: AttendanceScreen()),
                      ),
                      GoRoute(
                        path: 'adjustments',
                        builder: (context, state) =>
                            const SensitiveScreen(child: WageAdjustmentsScreen()),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'new',
                            builder: (context, state) =>
                                const SensitiveScreen(child: AdjustmentFormScreen()),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'payroll',
                        builder: (context, state) =>
                            const SensitiveScreen(child: PayrollPeriodsScreen()),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'new',
                            builder: (context, state) =>
                                const SensitiveScreen(child: PayrollPeriodFormScreen()),
                          ),
                          GoRoute(
                            path: ':periodId',
                            builder: (context, state) => SensitiveScreen(
                              child: PayrollPeriodDetailScreen(
                                periodId: state.pathParameters['periodId']!,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'finance',
                    builder: (context, state) => const SensitiveScreen(child: AccountsScreen()),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'new',
                        builder: (context, state) =>
                            const SensitiveScreen(child: AccountFormScreen()),
                      ),
                      GoRoute(
                        path: 'expenses',
                        builder: (context, state) => const SensitiveScreen(child: ExpensesScreen()),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'new',
                            builder: (context, state) =>
                                const SensitiveScreen(child: ExpenseFormScreen()),
                          ),
                          GoRoute(
                            path: ':expenseId',
                            builder: (context, state) => SensitiveScreen(
                              child: ExpenseDetailScreen(
                                expenseId: state.pathParameters['expenseId']!,
                              ),
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'transfers',
                        builder: (context, state) =>
                            const SensitiveScreen(child: TransfersScreen()),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'new',
                            builder: (context, state) =>
                                const SensitiveScreen(child: TransferFormScreen()),
                          ),
                          GoRoute(
                            path: ':transferId',
                            builder: (context, state) => SensitiveScreen(
                              child: TransferDetailScreen(
                                transferId: state.pathParameters['transferId']!,
                                deviationWarning: state.extra is String
                                    ? state.extra! as String
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'rates',
                        builder: (context, state) => const SensitiveScreen(child: RatesScreen()),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'new',
                            builder: (context, state) =>
                                const SensitiveScreen(child: RateFormScreen()),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'reports',
                        builder: (context, state) =>
                            const SensitiveScreen(child: FinancialReportsScreen()),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'admin',
                    builder: (context, state) => const SensitiveScreen(child: UsersScreen()),
                    routes: <RouteBase>[
                      // The static segment comes before the dynamic ones that
                      // would otherwise swallow it.
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => const SensitiveScreen(child: UserFormScreen()),
                      ),
                      GoRoute(
                        path: ':userId/permissions',
                        builder: (context, state) => SensitiveScreen(
                          child: UserPermissionsScreen(
                            userId: state.pathParameters['userId']!,
                            user: state.extra is AdminUser ? state.extra! as AdminUser : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'pending',
                    builder: (context, state) =>
                        const SensitiveScreen(child: PendingSubmissionsScreen()),
                  ),
                  GoRoute(
                    path: 'document-kit',
                    builder: (context, state) => const DocumentKitScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// A deep link's own location, when it is a signed-in destination worth
/// carrying through login and onboarding.
String? _requestedTarget(GoRouterState state, String location) {
  if (!AppRoutes.isIntendedPath(location)) return null;
  return AppRoutes.intendedTarget(state.uri.toString());
}

/// The current stage of the redirect chain.
StaffRouteStage _stage(Ref ref) {
  final bootstrap = ref.read(bootstrapProvider);
  if (bootstrap.isLoading) return StaffRouteStage.booting;
  if (bootstrap.hasError) return StaffRouteStage.startupFailed;
  if (bootstrap.requireValue.update == UpdateRequirement.hard) {
    return StaffRouteStage.updateRequired;
  }

  final SessionState session = ref.read(sessionStateProvider);
  if (session is SessionUnknown) return StaffRouteStage.booting;
  if (session is SessionSignedOut) {
    // A first launch introduces the app before sign-in. A restored session
    // never does: it already has an account, and blocking it on onboarding
    // would strand a user who cleared preferences but not the keystore.
    if (!ref.read(preferencesProvider).onboardingSeen) return StaffRouteStage.onboarding;
    return StaffRouteStage.signedOut;
  }

  final Session? signedIn = switch (session) {
    SessionSignedIn(:final session) || SessionExpired(:final session) => session,
    _ => null,
  };
  if (signedIn == null) return StaffRouteStage.booting;
  if (!signedIn.role.usesStaffApp) return StaffRouteStage.wrongRole;
  return StaffRouteStage.active;
}

/// A [Listenable] the router can refresh on, fed by the bootstrap, session,
/// permission and preference providers.
final class _RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.link_off, size: 40, color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(height: BkdSpacing.md),
              Text(l10n.route_not_found_title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: BkdSpacing.xs),
              Text(
                l10n.route_not_found_body,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: BkdSpacing.lg),
              BkdButton(
                label: l10n.staff_action_go_home,
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
