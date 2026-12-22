import 'dart:convert';
import 'dart:io';

import 'package:bkdash_api_client/bkdash_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final Map<String, Object?> contract = _readContract();

  test('every contract operation has a generated client method', () {
    final Map<String, String> sources = <String, String>{};
    final List<String> missing = <String>[];
    var count = 0;

    for (final operation in _operations(contract)) {
      count++;
      final Object? operationId = operation.operation['operationId'];
      final Object? tags = operation.operation['tags'];
      if (operationId is! String || tags is! List || tags.isEmpty || tags.first is! String) {
        missing.add('${operation.method} ${operation.path}: missing operationId or tag');
        continue;
      }
      final String tag = (tags.first as String).replaceAll('-', '_');
      final File file = File('lib/src/generated/$tag/${tag}_client.dart');
      if (!file.existsSync()) {
        missing.add('${operation.method} ${operation.path}: no $tag client');
        continue;
      }
      final String source = sources.putIfAbsent(file.path, file.readAsStringSync);
      final String methodName = _lowerCamel(operationId);
      final RegExp declaration = RegExp('\\b${RegExp.escape(methodName)}\\s*\\(');
      if (!declaration.hasMatch(source)) {
        missing.add('${operation.method} ${operation.path}: $tag client has no $methodName()');
      }
    }

    expect(count, 154);
    expect(missing, isEmpty);
  });

  test('the facade exposes every generated module', () {
    final BkdashApi api = BkdashApi(Dio());

    expect(api.attendance, isA<AttendanceClient>());
    expect(api.auth, isA<AuthClient>());
    expect(api.categories, isA<CategoriesClient>());
    expect(api.config, isA<ConfigClient>());
    expect(api.customers, isA<CustomersClient>());
    expect(api.dashboard, isA<DashboardClient>());
    expect(api.devices, isA<DevicesClient>());
    expect(api.finance, isA<FinanceClient>());
    expect(api.invoices, isA<InvoicesClient>());
    expect(api.items, isA<ItemsClient>());
    expect(api.me, isA<MeClient>());
    expect(api.orders, isA<OrdersClient>());
    expect(api.payments, isA<PaymentsClient>());
    expect(api.payroll, isA<PayrollClient>());
    expect(api.priceLists, isA<PriceListsClient>());
    expect(api.production, isA<ProductionClient>());
    expect(api.purchaseInvoices, isA<PurchaseInvoicesClient>());
    expect(api.reports, isA<ReportsClient>());
    expect(api.returns, isA<ReturnsClient>());
    expect(api.stock, isA<StockClient>());
    expect(api.stockAdjustments, isA<StockAdjustmentsClient>());
    expect(api.supplierPayments, isA<SupplierPaymentsClient>());
    expect(api.suppliers, isA<SuppliersClient>());
    expect(api.units, isA<UnitsClient>());
    expect(api.users, isA<UsersClient>());
    expect(api.wageAdjustments, isA<WageAdjustmentsClient>());
    expect(api.workers, isA<WorkersClient>());
  });

  test('the contract has no binary floating point schemas', () {
    final List<String> hits = <String>[];
    _walk(contract, r'$', (Object? value, String path) {
      if (value is Map<String, Object?> && value['type'] == 'number') {
        hits.add(path);
      }
    });

    expect(hits, isEmpty);
  });

  test('money, quantity and rate fields are never numeric schemas', () {
    final List<String> hits = <String>[];
    _walk(contract, r'$', (Object? value, String path) {
      if (value is! Map<String, Object?>) {
        return;
      }
      final Object? properties = value['properties'];
      if (properties is! Map<String, Object?>) {
        return;
      }
      for (final MapEntry<String, Object?> property in properties.entries) {
        if (!_moneyField.hasMatch(property.key)) {
          continue;
        }
        final Object? schema = property.value;
        if (schema is Map<String, Object?>) {
          final Object? type = schema['type'];
          if (type == 'integer' || type == 'number') {
            hits.add('$path.properties.${property.key} is $type');
          }
        }
      }
    });

    expect(hits, isEmpty);
  });

  test('unknown enum values survive a round trip', () {
    final AttendanceBulkRequestRecordsItemStatus unknown =
        AttendanceBulkRequestRecordsItemStatus.fromJson('FUTURE_STATUS');

    expect(unknown, isA<AttendanceBulkRequestRecordsItemStatusUnknown>());
    expect(unknown.toJson(), 'FUTURE_STATUS');
    expect(AttendanceBulkRequestRecordsItemStatus.fromJson('PRESENT').toJson(), 'PRESENT');
  });

  test('generated DTOs declare no double or num fields', () {
    final List<String> hits = <String>[];
    final RegExp field = RegExp(r'^\s+final\s+(double|num)\b', multiLine: true);
    for (final FileSystemEntity entity in Directory(
      'lib/src/generated',
    ).listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) {
        continue;
      }
      for (final RegExpMatch match in field.allMatches(entity.readAsStringSync())) {
        hits.add('${entity.path}: ${match.group(0)!.trim()}');
      }
    }

    expect(hits, isEmpty);
  });
}

Map<String, Object?> _readContract() {
  final Object? decoded = jsonDecode(File('../../contracts/openapi.json').readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    throw StateError('contracts/openapi.json is not an object');
  }
  return decoded;
}

Iterable<({String method, String path, Map<String, Object?> operation})> _operations(
  Map<String, Object?> contract,
) sync* {
  final Object? paths = contract['paths'];
  if (paths is! Map<String, Object?>) {
    return;
  }
  for (final MapEntry<String, Object?> pathEntry in paths.entries) {
    final Object? methods = pathEntry.value;
    if (methods is! Map<String, Object?>) {
      continue;
    }
    for (final MapEntry<String, Object?> methodEntry in methods.entries) {
      final String method = methodEntry.key.toLowerCase();
      if (!_httpMethods.contains(method)) {
        continue;
      }
      final Object? operation = methodEntry.value;
      if (operation is Map<String, Object?>) {
        yield (method: method, path: pathEntry.key, operation: operation);
      }
    }
  }
}

void _walk(Object? value, String path, void Function(Object?, String) visit) {
  visit(value, path);
  if (value is Map<String, Object?>) {
    for (final MapEntry<String, Object?> entry in value.entries) {
      _walk(entry.value, '$path.${entry.key}', visit);
    }
  } else if (value is List<Object?>) {
    for (var index = 0; index < value.length; index++) {
      _walk(value[index], '$path[$index]', visit);
    }
  }
}

String _lowerCamel(String value) {
  final List<String> parts = value
      .split('_')
      .where((String part) => part.isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) {
    return value;
  }
  final StringBuffer buffer = StringBuffer(parts.first[0].toLowerCase() + parts.first.substring(1));
  for (final String part in parts.skip(1)) {
    buffer
      ..write(part[0].toUpperCase())
      ..write(part.substring(1));
  }
  return buffer.toString();
}

final RegExp _moneyField = RegExp(
  r'(amount|price|cost|balance|quantity|qty|rate)$',
  caseSensitive: false,
);

const Set<String> _httpMethods = {'get', 'post', 'put', 'patch', 'delete', 'head', 'options'};
