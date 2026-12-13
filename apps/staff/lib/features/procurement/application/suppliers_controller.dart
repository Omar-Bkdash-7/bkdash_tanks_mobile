import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/paged_list.dart';
import '../data/suppliers_repository.dart';
import '../domain/supplier.dart';
import '../domain/supplier_statement.dart';

final suppliersRepositoryProvider = Provider<SuppliersSource>((ref) {
  return SuppliersRepository(ref.watch(authStackProvider).http.dio);
});

/// The suppliers list reads one search term at a time.
final class SuppliersQuery {
  const SuppliersQuery({this.search = ''});

  final String search;

  @override
  bool operator ==(Object other) => other is SuppliersQuery && other.search == search;

  @override
  int get hashCode => search.hashCode;
}

final suppliersControllerProvider =
    NotifierProvider<SuppliersController, PagedState<Supplier, SuppliersQuery>>(
      SuppliersController.new,
    );

/// The suppliers list (S5.1) on the shared paging engine of the app's lists.
final class SuppliersController extends PagedController<Supplier, SuppliersQuery> {
  SuppliersController() : super(const SuppliersQuery());

  @override
  String get listLabel => 'the suppliers';

  @override
  Object keyOf(Supplier item) => item.supplierId;

  @override
  Future<PagedPage<Supplier>> fetchPage({
    required SuppliersQuery query,
    required int limit,
    required int offset,
  }) async {
    final SupplierPage page = await ref
        .read(suppliersRepositoryProvider)
        .list(search: query.search, limit: limit, offset: offset);
    return PagedPage<Supplier>(items: page.suppliers, total: page.total);
  }

  /// The search field, trimmed before it reaches the contract; a new term
  /// starts at the first page with the old rows dropped.
  void search(String text) {
    final SuppliersQuery next = SuppliersQuery(search: text.trim());
    if (next == state.query) return;
    state = PagedState<Supplier, SuppliersQuery>(query: next, loading: true);
    unawaited(refresh());
  }
}

/// One supplier; a write re-reads it.
final supplierProvider = FutureProvider.autoDispose.family<Supplier, String>((ref, supplierId) {
  return ref.watch(suppliersRepositoryProvider).get(supplierId);
});

/// The supplier writes, each followed by a list refresh.
final class SupplierWrites {
  SupplierWrites(this._ref);

  final Ref _ref;

  Future<Supplier> create(SupplierWrite write, {required String idempotencyKey}) async {
    final Supplier supplier = await _ref
        .read(suppliersRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _afterList();
    return supplier;
  }

  Future<Supplier> update(
    String supplierId,
    SupplierWrite write, {
    required String idempotencyKey,
  }) async {
    final Supplier supplier = await _ref
        .read(suppliersRepositoryProvider)
        .update(supplierId, write, idempotencyKey: idempotencyKey);
    _afterList();
    _ref.invalidate(supplierProvider(supplierId));
    return supplier;
  }

  Future<Supplier> deactivate(String supplierId, {required String idempotencyKey}) async {
    final Supplier supplier = await _ref
        .read(suppliersRepositoryProvider)
        .deactivate(supplierId, idempotencyKey: idempotencyKey);
    _afterList();
    _ref.invalidate(supplierProvider(supplierId));
    return supplier;
  }

  Future<SupplierStatementEntry> openingBalance(
    String supplierId,
    SupplierOpeningBalance write, {
    required String idempotencyKey,
  }) async {
    final SupplierStatementEntry entry = await _ref
        .read(suppliersRepositoryProvider)
        .openingBalance(supplierId, write, idempotencyKey: idempotencyKey);
    _ref.invalidate(supplierProvider(supplierId));
    return entry;
  }

  void _afterList() => unawaited(_ref.read(suppliersControllerProvider.notifier).refresh());
}

final supplierWritesProvider = Provider<SupplierWrites>(SupplierWrites.new);

/// One currency of one supplier's ledger.
final class SupplierStatementQuery {
  const SupplierStatementQuery({required this.supplierId, required this.currency});

  final String supplierId;
  final String currency;

  @override
  bool operator ==(Object other) =>
      other is SupplierStatementQuery &&
      other.supplierId == supplierId &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(supplierId, currency);
}

final supplierStatementProvider = FutureProvider.autoDispose
    .family<SupplierStatement, SupplierStatementQuery>((ref, query) {
      return ref
          .watch(suppliersRepositoryProvider)
          .statement(query.supplierId, currency: query.currency);
    });

/// The same currency rendered as CSV.
///
/// The contract answers `format=CSV` with the JSON statement **and** the
/// document in `csv`, so the share is a second read, not a local re-render: the
/// columns stay the backend's. The read is a plain call and not a provider,
/// because nothing watches it and an unlistened `autoDispose` provider would be
/// dropped before it answered.
Future<String> readSupplierCsv(SuppliersSource source, SupplierStatementQuery query) async {
  final SupplierStatement statement = await source.statement(
    query.supplierId,
    currency: query.currency,
    format: SupplierStatementFormat.csv,
  );
  final String? csv = statement.csv;
  if (csv == null || csv.trim().isEmpty) {
    throw const FormatException('the CSV statement carries no csv');
  }
  return csv;
}

/// Hands the CSV to the device: the clipboard, which every staff build has.
final supplierCsvShareProvider = Provider<Future<void> Function(String csv)>(
  (ref) =>
      (csv) => Clipboard.setData(ClipboardData(text: csv)),
);
