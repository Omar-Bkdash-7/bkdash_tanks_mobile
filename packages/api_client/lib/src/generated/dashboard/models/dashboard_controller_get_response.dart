import 'dashboard_controller_get_response_accounts.dart';
import 'dashboard_controller_get_response_customers.dart';
import 'dashboard_controller_get_response_stock.dart';
import 'dashboard_controller_get_response_suppliers.dart';
import 'dashboard_controller_get_response_today_sales.dart';

class DashboardControllerGetResponse {
  const DashboardControllerGetResponse({
    required this.generatedAt,
    required this.businessDate,
    required this.baseCurrency,
    required this.partial,
    required this.customers,
    required this.suppliers,
    required this.stock,
    required this.accounts,
    required this.todaySales,
  });

  factory DashboardControllerGetResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("customers")) {
      throw ArgumentError("Missing required property: customers");
    }
    if (!json.containsKey("suppliers")) {
      throw ArgumentError("Missing required property: suppliers");
    }
    if (!json.containsKey("stock")) {
      throw ArgumentError("Missing required property: stock");
    }
    if (!json.containsKey("accounts")) {
      throw ArgumentError("Missing required property: accounts");
    }
    if (!json.containsKey("todaySales")) {
      throw ArgumentError("Missing required property: todaySales");
    }
    return DashboardControllerGetResponse(
      generatedAt: DateTime.parse(json["generatedAt"] as String).toUtc(),
      businessDate: json["businessDate"] as String,
      baseCurrency: json["baseCurrency"] as String,
      partial: json["partial"] as bool,
      customers: DashboardControllerGetResponseCustomers.fromJson(json["customers"]),
      suppliers: DashboardControllerGetResponseSuppliers.fromJson(json["suppliers"]),
      stock: DashboardControllerGetResponseStock.fromJson(json["stock"]),
      accounts: DashboardControllerGetResponseAccounts.fromJson(json["accounts"]),
      todaySales: DashboardControllerGetResponseTodaySales.fromJson(json["todaySales"]),
    );
  }

  final DateTime generatedAt;

  final String businessDate;

  final String baseCurrency;

  final bool partial;

  final DashboardControllerGetResponseCustomers customers;

  final DashboardControllerGetResponseSuppliers suppliers;

  final DashboardControllerGetResponseStock stock;

  final DashboardControllerGetResponseAccounts accounts;

  final DashboardControllerGetResponseTodaySales todaySales;

  static const _knownKeys = <String>{
    "generatedAt",
    "businessDate",
    "baseCurrency",
    "partial",
    "customers",
    "suppliers",
    "stock",
    "accounts",
    "todaySales",
  };

  Map<String, Object?> toJson() => {
    "generatedAt": this.generatedAt.toUtc().toIso8601String(),
    "businessDate": this.businessDate,
    "baseCurrency": this.baseCurrency,
    "partial": this.partial,
    "customers": this.customers.toJson(),
    "suppliers": this.suppliers.toJson(),
    "stock": this.stock.toJson(),
    "accounts": this.accounts.toJson(),
    "todaySales": this.todaySales.toJson(),
  };
}
