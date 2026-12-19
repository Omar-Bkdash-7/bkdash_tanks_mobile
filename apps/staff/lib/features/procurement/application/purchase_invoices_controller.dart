import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../inventory/application/inventory_providers.dart';
import '../../inventory/application/paged_list.dart';
import '../../inventory/domain/item.dart';
import '../data/purchase_invoices_repository.dart';
import '../domain/purchase_invoice.dart';

final purchaseInvoicesRepositoryProvider = Provider<PurchaseInvoicesSource>((ref) {
  return PurchaseInvoicesRepository(ref.watch(authStackProvider).http.dio);
});

/// The purchase invoice list, scoped to one supplier when a route names one.
final class PurchaseInvoicesQuery {
  const PurchaseInvoicesQuery({this.supplierId});

  final String? supplierId;

  @override
  bool operator ==(Object other) =>
      other is PurchaseInvoicesQuery && other.supplierId == supplierId;

  @override
  int get hashCode => supplierId.hashCode;
}

final purchaseInvoicesControllerProvider =
    NotifierProvider<
      PurchaseInvoicesController,
      PagedState<PurchaseInvoice, PurchaseInvoicesQuery>
    >(PurchaseInvoicesController.new);

/// The purchase invoices of S5.2 on the shared paging engine.
final class PurchaseInvoicesController
    extends PagedController<PurchaseInvoice, PurchaseInvoicesQuery> {
  PurchaseInvoicesController() : super(const PurchaseInvoicesQuery());

  @override
  String get listLabel => 'the purchase invoices';

  @override
  Object keyOf(PurchaseInvoice item) => item.invoiceId;

  @override
  Future<PagedPage<PurchaseInvoice>> fetchPage({
    required PurchaseInvoicesQuery query,
    required int limit,
    required int offset,
  }) async {
    final PurchaseInvoicePage page = await ref
        .read(purchaseInvoicesRepositoryProvider)
        .list(supplierId: query.supplierId, limit: limit, offset: offset);
    return PagedPage<PurchaseInvoice>(items: page.invoices, total: page.total);
  }

  /// Folds a supplier detail link into the first read.
  ///
  /// The route decides the scope: entering the list without a supplier clears
  /// the one a previous visit left behind.
  void applySupplier(String? supplierId) {
    final PurchaseInvoicesQuery next = PurchaseInvoicesQuery(supplierId: supplierId);
    if (next == state.query) return;
    state = PagedState<PurchaseInvoice, PurchaseInvoicesQuery>(query: next, loading: true);
    if (bootPending) return;
    unawaited(refresh());
  }
}

/// One purchase invoice with its lines; a write re-reads it.
final purchaseInvoiceProvider = FutureProvider.autoDispose.family<PurchaseInvoice, String>((
  ref,
  invoiceId,
) {
  return ref.watch(purchaseInvoicesRepositoryProvider).get(invoiceId);
});

/// The invoices of one supplier that money can still settle.
final openPurchaseInvoicesProvider = FutureProvider.autoDispose.family<PurchaseInvoicePage, String>(
  (ref, supplierId) async {
    final PurchaseInvoicePage page = await ref
        .watch(purchaseInvoicesRepositoryProvider)
        .list(supplierId: supplierId, limit: 20);
    return PurchaseInvoicePage(
      invoices: page.invoices
          .where(
            (invoice) =>
                invoice.status == PurchaseInvoiceStatus.confirmed &&
                invoice.paymentStatus != PurchasePaymentStatus.paid,
          )
          .toList(growable: false),
      total: page.total,
      limit: page.limit,
      offset: page.offset,
    );
  },
);

/// Searches inventory items for the purchase invoice line picker.
typedef PurchaseItemSearch = Future<List<Item>> Function(String term);

final purchaseItemSearchProvider = Provider<PurchaseItemSearch>((ref) {
  final source = ref.watch(itemsRepositoryProvider);
  return (String term) async {
    final ItemPage page = await source.list(search: term.trim(), limit: 20);
    return page.items;
  };
});

/// The draft create and the draft edit.
final class PurchaseInvoiceWrites {
  PurchaseInvoiceWrites(this._ref);

  final Ref _ref;

  Future<PurchaseInvoice> create(
    PurchaseInvoiceWrite write, {
    required String idempotencyKey,
  }) async {
    final PurchaseInvoice invoice = await _ref
        .read(purchaseInvoicesRepositoryProvider)
        .create(write, idempotencyKey: idempotencyKey);
    _refreshList();
    return invoice;
  }

  Future<PurchaseInvoice> update(
    String invoiceId,
    PurchaseInvoiceWrite write, {
    required int expectedVersion,
    required String idempotencyKey,
  }) async {
    final PurchaseInvoice invoice = await _ref
        .read(purchaseInvoicesRepositoryProvider)
        .update(invoiceId, write, expectedVersion: expectedVersion, idempotencyKey: idempotencyKey);
    _refreshList();
    _ref.invalidate(purchaseInvoiceProvider(invoiceId));
    return invoice;
  }

  void _refreshList() =>
      unawaited(_ref.read(purchaseInvoicesControllerProvider.notifier).refresh());
}

final purchaseInvoiceWritesProvider = Provider<PurchaseInvoiceWrites>(PurchaseInvoiceWrites.new);
