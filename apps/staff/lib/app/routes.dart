/// Every location the staff app knows, in one place.
///
/// The shell destinations of design/02 are Home · Sales · Inventory ·
/// Production · More; procurement, HR, finance and admin live under More.
/// Auth, onboarding and the startup gates sit outside the signed-in shell.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const startupError = '/startup-error';
  static const update = '/update';
  static const onboarding = '/onboarding';

  static const login = '/login';
  static const otp = '/otp';

  static const home = '/home';

  /// The sales branch opens on the customers list (S2.1); orders and invoices
  /// join it as their screens land.
  static const sales = '/sales';
  static const customerDetail = '/sales/customers';

  /// One customer's snapshot (S2.1).
  static String customer(String customerId) => '$customerDetail/$customerId';

  /// The create form and the edit form of S2.2.
  static const customerNew = '$customerDetail/new';
  static String customerEdit(String customerId) => '$customerDetail/$customerId/edit';

  /// One customer's ledger in one currency (S2.7); `currency` picks the
  /// secondary one.
  static String customerStatement(String customerId, {String? currency}) => Uri(
    path: '${customer(customerId)}/statement',
    queryParameters: <String, String>{'currency': ?currency},
  ).toString();

  /// The price lists of S2.3.
  static const priceLists = '/sales/price-lists';
  static String priceList(String priceListId) => '$priceLists/$priceListId';

  /// The orders of S2.4, and the staff create form.
  static const orders = '/sales/orders';
  static const orderNew = '$orders/new';
  static String order(String orderId) => '$orders/$orderId';

  /// The invoices of S2.5, the create form and the from-order form.
  static const invoices = '/sales/invoices';
  static const invoiceNew = '$invoices/new';
  static String invoice(String invoiceId) => '$invoices/$invoiceId';
  static String invoiceFromOrder(String orderId) => '$invoiceNew?orderId=$orderId';

  /// The receipts of S3.1/S3.2, the record form and one receipt.
  static const payments = '/sales/payments';
  static const paymentNew = '$payments/new';
  static String payment(String paymentId) => '$payments/$paymentId';

  /// The counter flow of S3.3.
  static const cashSale = '/sales/cash-sale';

  /// The returns of S3.4, the create form and one return.
  static const returns = '/sales/returns';
  static const returnNew = '$returns/new';
  static String salesReturn(String returnId) => '$returns/$returnId';
  static String returnFromInvoice(String invoiceId) => '$returnNew?invoiceId=$invoiceId';

  /// The inventory branch opens on the items list (S4.1); balances, the ledger,
  /// the availability check, categories and stocktakes hang off it.
  static const inventory = '/inventory';

  /// The item list and one item.
  static const itemNew = '$inventory/items/new';
  static String item(String itemId) => '$inventory/items/$itemId';
  static String itemEdit(String itemId) => '${item(itemId)}/edit';

  /// The balances view (S4.2).
  static const balances = '$inventory/balances';

  /// The ledger (S4.2), whole or for one item.
  static const ledger = '$inventory/ledger';
  static String ledgerFor(String itemId) =>
      Uri(path: ledger, queryParameters: <String, String>{'itemId': itemId}).toString();

  /// The quick availability check (S4.3).
  static const availability = '$inventory/availability';

  /// The categories of S4.4.
  static const categories = '$inventory/categories';

  /// The measurement units and their item-type options.
  static const units = '$inventory/units';

  /// The adjustment documents and the counting loop (S4.5).
  static const stocktakes = '$inventory/stocktakes';
  static const stocktakeNew = '$stocktakes/new';
  static String stocktake(String adjustmentId) => '$stocktakes/$adjustmentId';

  /// The production branch opens on the equipment list (S6.1); recipes and
  /// runs hang off it.
  static const production = '/production';

  /// The equipment create form and one piece of equipment (S6.1).
  static const equipmentNew = '$production/new';
  static String equipment(String equipmentId) => '$production/$equipmentId';
  static String equipmentEdit(String equipmentId) => '${equipment(equipmentId)}/edit';

  /// The recipes of S6.2, the create form and one recipe.
  static const boms = '$production/boms';
  static const bomNew = '$boms/new';
  static String bom(String bomId) => '$boms/$bomId';
  static String bomEdit(String bomId) => '${bom(bomId)}/edit';

  /// The runs of S6.3, the plan form and one run.
  static const runs = '$production/runs';
  static const runNew = '$runs/new';
  static String run(String runId) => '$runs/$runId';

  /// The fuel records of S6.4, the record form and one record.
  static const fuel = '$production/fuel';
  static const fuelNew = '$fuel/new';
  static String fuelLog(String usageId) => '$fuel/$usageId';

  /// The waste, output and fuel reports of S6.5.
  static const reports = '$production/reports';

  static const more = '/more';

  /// The procurement branch opens on the suppliers list (S5.1); purchase
  /// invoices and supplier payments join it as their screens land.
  static const procurement = '/more/procurement';

  /// The supplier create form and one supplier (S5.1).
  static const supplierNew = '$procurement/new';
  static String supplier(String supplierId) => '$procurement/$supplierId';
  static String supplierEdit(String supplierId) => '${supplier(supplierId)}/edit';

  /// One supplier's ledger in one currency (S5.1); `currency` picks the
  /// secondary one.
  static String supplierStatement(String supplierId, {String? currency}) => Uri(
    path: '${supplier(supplierId)}/statement',
    queryParameters: <String, String>{'currency': ?currency},
  ).toString();

  /// The purchase invoices of S5.2, the create form and one invoice.
  static const purchaseInvoices = '$procurement/invoices';
  static const purchaseInvoiceNew = '$purchaseInvoices/new';
  static String purchaseInvoice(String invoiceId) => '$purchaseInvoices/$invoiceId';
  static String purchaseInvoiceEdit(String invoiceId) => '${purchaseInvoice(invoiceId)}/edit';

  /// The supplier payments of S5.3, the record form and one payment.
  static const supplierPayments = '$procurement/payments';
  static const supplierPaymentNew = '$supplierPayments/new';
  static String supplierPayment(String paymentId) => '$supplierPayments/$paymentId';

  /// The HR branch opens on the workers list (S7.1); attendance, wage
  /// adjustments and payroll hang off it.
  static const hr = '/more/hr';
  static const workerNew = '$hr/workers/new';
  static String worker(String workerId) => '$hr/workers/$workerId';
  static String workerEdit(String workerId) => '${worker(workerId)}/edit';

  /// The daily roll-call of S7.2.
  static const attendance = '$hr/attendance';

  /// The wage adjustments of S7.3 and the create form.
  static const wageAdjustments = '$hr/adjustments';
  static const wageAdjustmentNew = '$wageAdjustments/new';

  /// The payroll periods of S7.4, the create form and one period.
  static const payroll = '$hr/payroll';
  static const payrollNew = '$payroll/new';
  static String payrollPeriod(String periodId) => '$payroll/$periodId';

  /// The finance branch opens on the accounts and balances list (S8.1); the
  /// create form hangs off it, the expenses list with its record form and
  /// detail (S8.2), the transfers list with its form and detail (S8.3), and
  /// the exchange rates screen with its record form (S8.4).
  static const finance = '/more/finance';
  static const accountNew = '$finance/new';
  static const expenses = '$finance/expenses';
  static const expenseNew = '$expenses/new';
  static String expense(String expenseId) => '$expenses/$expenseId';
  static const transfers = '$finance/transfers';
  static const transferNew = '$transfers/new';
  static String transfer(String transferId) => '$transfers/$transferId';
  static const rates = '$finance/rates';
  static const rateNew = '$rates/new';

  /// The financial reports of S8.5 (`reports:read`), reached from finance and
  /// the More module card. The constant is not `reports`: that name already
  /// belongs to the production reports of S6.5.
  static const financeReports = '$finance/reports';

  /// The user administration branch of S9.1: the users list, the create form
  /// and one staff user's permission editor.
  static const admin = '/more/admin';
  static const adminNew = '$admin/new';
  static String adminUserPermissions(String userId) => '$admin/$userId/permissions';

  /// The persisted unresolved postings and the S0.4 component sample.
  static const pendingSubmissions = '/more/pending';
  static const documentKit = '/more/document-kit';

  static const settings = '/settings';

  /// The signed-in explanation when a route needs a permission the account
  /// does not hold.
  static const notAllowed = '/not-allowed';

  /// A customer account in the staff app: the server issued a valid session,
  /// but this is the wrong audience for it.
  static const wrongApp = '/staff-only';

  /// Locations a signed-out visitor may stay on.
  static const Set<String> public = {login, otp};

  /// Bootstrap locations that are shown before the session decides anything.
  static const Set<String> startup = {splash, startupError, update};

  /// The signed-in shell, its static routes and the two signed-in
  /// explanations. Dynamic detail routes are matched by prefix instead.
  static const Set<String> signedInOnly = {
    home,
    sales,
    customerDetail,
    customerNew,
    priceLists,
    orders,
    orderNew,
    invoices,
    invoiceNew,
    payments,
    paymentNew,
    cashSale,
    returns,
    returnNew,
    inventory,
    itemNew,
    balances,
    ledger,
    availability,
    categories,
    units,
    stocktakes,
    stocktakeNew,
    production,
    equipmentNew,
    boms,
    bomNew,
    runs,
    runNew,
    fuel,
    fuelNew,
    reports,
    more,
    procurement,
    supplierNew,
    purchaseInvoices,
    purchaseInvoiceNew,
    supplierPayments,
    supplierPaymentNew,
    hr,
    workerNew,
    attendance,
    wageAdjustments,
    wageAdjustmentNew,
    payroll,
    payrollNew,
    finance,
    accountNew,
    expenses,
    expenseNew,
    transfers,
    transferNew,
    rates,
    rateNew,
    financeReports,
    admin,
    adminNew,
    pendingSubmissions,
    documentKit,
    settings,
    notAllowed,
    wrongApp,
  };

  /// Targets a deep link may carry through login or onboarding. The two
  /// explanation screens are deliberately absent: they are outcomes, not
  /// places a crafted `from` should be able to force.
  static const Set<String> intendedOnly = {
    home,
    sales,
    customerDetail,
    customerNew,
    priceLists,
    orders,
    orderNew,
    invoices,
    invoiceNew,
    payments,
    paymentNew,
    cashSale,
    returns,
    returnNew,
    inventory,
    itemNew,
    balances,
    ledger,
    availability,
    categories,
    units,
    stocktakes,
    stocktakeNew,
    production,
    equipmentNew,
    boms,
    bomNew,
    runs,
    runNew,
    fuel,
    fuelNew,
    reports,
    more,
    procurement,
    supplierNew,
    purchaseInvoices,
    purchaseInvoiceNew,
    supplierPayments,
    supplierPaymentNew,
    hr,
    workerNew,
    attendance,
    wageAdjustments,
    wageAdjustmentNew,
    payroll,
    payrollNew,
    finance,
    accountNew,
    expenses,
    expenseNew,
    transfers,
    transferNew,
    rates,
    rateNew,
    financeReports,
    admin,
    adminNew,
    pendingSubmissions,
    documentKit,
    settings,
  };

  /// The dynamic detail routes a deep link may carry, by route prefix.
  ///
  /// Notifications point at one order or invoice (`design/02`), so a `from`
  /// cannot be limited to the list routes above. Only routes under a signed-in
  /// module are listed; auth and explanation screens stay unreachable.
  static const Set<String> intendedPrefixes = {
    '$customerDetail/',
    '$priceLists/',
    '$orders/',
    '$invoices/',
    '$payments/',
    '$returns/',
    '$inventory/',
    '$procurement/',
    '$production/',
    '$hr/',
    '$finance/',
    '$admin/',
  };

  /// Every static route this app defines, used to tell an unknown deep link
  /// from a destination a redirect may compute.
  static const Set<String> known = {...startup, ...public, onboarding, ...signedInOnly};

  /// Whether [path] is a signed-in destination a deep link may carry.
  ///
  /// Segment `..` (including its percent-encoded form, which [Uri.path]
  /// decodes) is rejected so a crafted link cannot climb out of a permitted
  /// prefix and land on sign-in or the explanation screens.
  static bool isIntendedPath(String path) {
    final List<String> segments = path.split('/');
    if (segments.contains('.') || segments.contains('..')) return false;
    return intendedOnly.contains(path) || intendedPrefixes.any((prefix) => path.startsWith(prefix));
  }

  /// Whether [uri] is an in-app path or an https link on this build's host.
  ///
  /// The Android App Links filter already restricts the host; this check is
  /// the second line of defence for an explicit intent that bypasses it and
  /// for warm link updates that arrive after launch.
  static bool isTrustedLinkUri(Uri uri, {required String linkHost}) {
    if (uri.hasScheme || uri.hasAuthority) {
      return uri.scheme == 'https' &&
          uri.hasAuthority &&
          uri.host == linkHost &&
          uri.userInfo.isEmpty &&
          (!uri.hasPort || uri.port == 443);
    }
    return uri.path.startsWith('/') && !uri.path.startsWith('//');
  }

  /// The in-app location a platform cold-start route asks for, or null.
  ///
  /// Android hands the launch intent URI to Flutter as its initial route: a
  /// path-only route or a full https App Link. Only this deployment's host and
  /// a signed-in destination are honoured; anything else starts normally.
  static String? coldStartLocation(String? raw, {required String linkHost}) {
    if (raw == null) return null;
    final String trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == '/') return null;
    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    if (!isTrustedLinkUri(uri, linkHost: linkHost)) return null;
    final String candidate = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
    return intendedTarget(candidate);
  }

  /// A target a redirect may carry through login or onboarding, or null.
  ///
  /// Only a signed-in shell location is accepted: a crafted `from` must not be
  /// able to send the user to an auth screen, another origin or an explanation
  /// screen that assumes a state it is not in.
  static String? intendedTarget(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (!raw.startsWith('/') || raw.startsWith('//')) return null;

    final Uri? uri = Uri.tryParse(raw);
    if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
    if (!isIntendedPath(uri.path)) return null;
    return uri.toString();
  }

  /// [route] carrying [from] as its `from` query, encoded once.
  static String withFrom(String route, String? from) {
    if (from == null) return route;
    return Uri(path: route, queryParameters: <String, String>{'from': from}).toString();
  }

  /// The OTP step for [email], carrying the deep link's target.
  static String otpFor({required String email, String? from}) {
    return Uri(
      path: otp,
      queryParameters: <String, String>{'email': email, 'from': ?from},
    ).toString();
  }

  /// Login with the address already filled in.
  static String loginFor(String email, {String? from}) {
    return Uri(
      path: login,
      queryParameters: <String, String>{if (email.isNotEmpty) 'email': email, 'from': ?from},
    ).toString();
  }
}
