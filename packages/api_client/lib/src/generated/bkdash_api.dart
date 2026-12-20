import 'package:dio/dio.dart' as transport;

import 'exports.dart'
    as clients
    show
        AttendanceClient,
        AuthClient,
        CategoriesClient,
        ConfigClient,
        CustomersClient,
        DashboardClient,
        DevicesClient,
        FinanceClient,
        InvoicesClient,
        ItemsClient,
        MeClient,
        OrdersClient,
        PaymentsClient,
        PayrollClient,
        PriceListsClient,
        ProductionClient,
        PurchaseInvoicesClient,
        ReportsClient,
        ReturnsClient,
        StockClient,
        StockAdjustmentsClient,
        SupplierPaymentsClient,
        SuppliersClient,
        UnitsClient,
        UsersClient,
        WageAdjustmentsClient,
        WorkersClient;

export 'exports.dart';

final class BkdashApi {
  /// API title from info.title.
  static const String title = "bkdash API — /v1 contract";

  /// API version from info.version.
  static const String apiVersion = "1.0.0";

  /// Exact Swagger or OpenAPI version.
  static const String specVersion = "3.0.0";

  BkdashApi(this._client);
  final transport.Dio _client;

  late final clients.AttendanceClient attendance = clients.AttendanceClient(_client);
  late final clients.AuthClient auth = clients.AuthClient(_client);
  late final clients.CategoriesClient categories = clients.CategoriesClient(_client);
  late final clients.ConfigClient config = clients.ConfigClient(_client);
  late final clients.CustomersClient customers = clients.CustomersClient(_client);
  late final clients.DashboardClient dashboard = clients.DashboardClient(_client);
  late final clients.DevicesClient devices = clients.DevicesClient(_client);
  late final clients.FinanceClient finance = clients.FinanceClient(_client);
  late final clients.InvoicesClient invoices = clients.InvoicesClient(_client);
  late final clients.ItemsClient items = clients.ItemsClient(_client);
  late final clients.MeClient me = clients.MeClient(_client);
  late final clients.OrdersClient orders = clients.OrdersClient(_client);
  late final clients.PaymentsClient payments = clients.PaymentsClient(_client);
  late final clients.PayrollClient payroll = clients.PayrollClient(_client);
  late final clients.PriceListsClient priceLists = clients.PriceListsClient(_client);
  late final clients.ProductionClient production = clients.ProductionClient(_client);
  late final clients.PurchaseInvoicesClient purchaseInvoices = clients.PurchaseInvoicesClient(
    _client,
  );
  late final clients.ReportsClient reports = clients.ReportsClient(_client);
  late final clients.ReturnsClient returns = clients.ReturnsClient(_client);
  late final clients.StockClient stock = clients.StockClient(_client);
  late final clients.StockAdjustmentsClient stockAdjustments = clients.StockAdjustmentsClient(
    _client,
  );
  late final clients.SupplierPaymentsClient supplierPayments = clients.SupplierPaymentsClient(
    _client,
  );
  late final clients.SuppliersClient suppliers = clients.SuppliersClient(_client);
  late final clients.UnitsClient units = clients.UnitsClient(_client);
  late final clients.UsersClient users = clients.UsersClient(_client);
  late final clients.WageAdjustmentsClient wageAdjustments = clients.WageAdjustmentsClient(_client);
  late final clients.WorkersClient workers = clients.WorkersClient(_client);
}
