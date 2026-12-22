import 'package:go_router/go_router.dart';

import '../../features/admin/domain/staff_user.dart';
import '../../features/admin/presentation/user_form_screen.dart';
import '../../features/admin/presentation/user_permissions_screen.dart';
import '../../features/admin/presentation/users_screen.dart';
import '../../features/document_kit/presentation/document_kit_screen.dart';
import '../../features/finance/presentation/account_form_screen.dart';
import '../../features/finance/presentation/accounts_screen.dart';
import '../../features/finance/presentation/expense_detail_screen.dart';
import '../../features/finance/presentation/expense_form_screen.dart';
import '../../features/finance/presentation/expenses_screen.dart';
import '../../features/finance/presentation/financial_reports_screen.dart';
import '../../features/finance/presentation/rate_form_screen.dart';
import '../../features/finance/presentation/rates_screen.dart';
import '../../features/finance/presentation/transfer_detail_screen.dart';
import '../../features/finance/presentation/transfer_form_screen.dart';
import '../../features/finance/presentation/transfers_screen.dart';
import '../../features/hr/presentation/adjustment_form_screen.dart';
import '../../features/hr/presentation/adjustments_screen.dart';
import '../../features/hr/presentation/attendance_screen.dart';
import '../../features/hr/presentation/payroll_period_detail_screen.dart';
import '../../features/hr/presentation/payroll_period_form_screen.dart';
import '../../features/hr/presentation/payroll_periods_screen.dart';
import '../../features/hr/presentation/worker_detail_screen.dart';
import '../../features/hr/presentation/worker_form_screen.dart';
import '../../features/hr/presentation/workers_screen.dart';
import '../../features/navigation/presentation/more_screen.dart';
import '../../features/pending/presentation/pending_submissions_screen.dart';
import '../../features/privacy/presentation/sensitive_screen.dart';
import '../../features/procurement/presentation/purchase_invoice_detail_screen.dart';
import '../../features/procurement/presentation/purchase_invoice_form_screen.dart';
import '../../features/procurement/presentation/purchase_invoices_screen.dart';
import '../../features/procurement/presentation/supplier_detail_screen.dart';
import '../../features/procurement/presentation/supplier_form_screen.dart';
import '../../features/procurement/presentation/supplier_payment_detail_screen.dart';
import '../../features/procurement/presentation/supplier_payment_form_screen.dart';
import '../../features/procurement/presentation/supplier_payments_screen.dart';
import '../../features/procurement/presentation/supplier_statement_screen.dart';
import '../../features/procurement/presentation/suppliers_screen.dart';
import '../routes.dart';

/// The More branch: procurement, HR, finance, admin, the pending tray and the
/// document kit. Sensitive destinations carry [SensitiveScreen].
StatefulShellBranch moreBranch() => StatefulShellBranch(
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
              builder: (context, state) =>
                  PurchaseInvoicesScreen(supplierId: state.uri.queryParameters['supplierId']),
              routes: <RouteBase>[
                GoRoute(
                  path: 'new',
                  builder: (context, state) => PurchaseInvoiceFormScreen(
                    supplierId: state.uri.queryParameters['supplierId'],
                  ),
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
              builder: (context, state) => SensitiveScreen(
                child: SupplierPaymentsScreen(supplierId: state.uri.queryParameters['supplierId']),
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
              builder: (context, state) => const SensitiveScreen(child: WorkerFormScreen()),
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
              builder: (context, state) => const SensitiveScreen(child: AttendanceScreen()),
            ),
            GoRoute(
              path: 'adjustments',
              builder: (context, state) => const SensitiveScreen(child: WageAdjustmentsScreen()),
              routes: <RouteBase>[
                GoRoute(
                  path: 'new',
                  builder: (context, state) => const SensitiveScreen(child: AdjustmentFormScreen()),
                ),
              ],
            ),
            GoRoute(
              path: 'payroll',
              builder: (context, state) => const SensitiveScreen(child: PayrollPeriodsScreen()),
              routes: <RouteBase>[
                GoRoute(
                  path: 'new',
                  builder: (context, state) =>
                      const SensitiveScreen(child: PayrollPeriodFormScreen()),
                ),
                GoRoute(
                  path: ':periodId',
                  builder: (context, state) => SensitiveScreen(
                    child: PayrollPeriodDetailScreen(periodId: state.pathParameters['periodId']!),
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
              builder: (context, state) => const SensitiveScreen(child: AccountFormScreen()),
            ),
            GoRoute(
              path: 'expenses',
              builder: (context, state) => const SensitiveScreen(child: ExpensesScreen()),
              routes: <RouteBase>[
                GoRoute(
                  path: 'new',
                  builder: (context, state) => const SensitiveScreen(child: ExpenseFormScreen()),
                ),
                GoRoute(
                  path: ':expenseId',
                  builder: (context, state) => SensitiveScreen(
                    child: ExpenseDetailScreen(expenseId: state.pathParameters['expenseId']!),
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'transfers',
              builder: (context, state) => const SensitiveScreen(child: TransfersScreen()),
              routes: <RouteBase>[
                GoRoute(
                  path: 'new',
                  builder: (context, state) => const SensitiveScreen(child: TransferFormScreen()),
                ),
                GoRoute(
                  path: ':transferId',
                  builder: (context, state) => SensitiveScreen(
                    child: TransferDetailScreen(
                      transferId: state.pathParameters['transferId']!,
                      deviationWarning: state.extra is String ? state.extra! as String : null,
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
                  builder: (context, state) => const SensitiveScreen(child: RateFormScreen()),
                ),
              ],
            ),
            GoRoute(
              path: 'reports',
              builder: (context, state) => const SensitiveScreen(child: FinancialReportsScreen()),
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
          builder: (context, state) => const SensitiveScreen(child: PendingSubmissionsScreen()),
        ),
        GoRoute(path: 'document-kit', builder: (context, state) => const DocumentKitScreen()),
      ],
    ),
  ],
);
