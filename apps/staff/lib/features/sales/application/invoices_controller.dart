import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/exchange_rates_repository.dart';
import '../data/invoices_repository.dart';
import '../domain/invoice.dart';
import '../domain/official_rates.dart';

final invoicesRepositoryProvider = Provider<InvoicesSource>((ref) {
  return InvoicesRepository(ref.watch(authStackProvider).http.dio);
});

final exchangeRatesRepositoryProvider = Provider<ExchangeRatesSource>((ref) {
  return ExchangeRatesRepository(ref.watch(authStackProvider).http.dio);
});

/// The official rates, or [OfficialRates.empty] when the account cannot read
/// them. The form then asks for the rate instead of blocking on a 403.
final officialRatesProvider = FutureProvider<OfficialRates>((ref) async {
  try {
    return await ref.watch(exchangeRatesRepositoryProvider).current();
  } on ForbiddenFailure {
    return OfficialRates.empty;
  } on AppFailure {
    return OfficialRates.empty;
  }
});

/// The filters the invoices list sends.
final class InvoicesQuery {
  const InvoicesQuery({
    this.search = '',
    this.status,
    this.paymentStatus,
    this.customerId,
    this.orderId,
  });

  final String search;
  final InvoiceStatus? status;
  final InvoicePaymentStatus? paymentStatus;
  final String? customerId;
  final String? orderId;

  InvoicesQuery withSearch(String value) => InvoicesQuery(
    search: value,
    status: status,
    paymentStatus: paymentStatus,
    customerId: customerId,
    orderId: orderId,
  );

  @override
  bool operator ==(Object other) =>
      other is InvoicesQuery &&
      other.search == search &&
      other.status == status &&
      other.paymentStatus == paymentStatus &&
      other.customerId == customerId &&
      other.orderId == orderId;

  @override
  int get hashCode => Object.hash(search, status, paymentStatus, customerId, orderId);
}

final class InvoicesState {
  const InvoicesState({
    this.items = const <Invoice>[],
    this.total = 0,
    this.query = const InvoicesQuery(),
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.moreFailure,
    this.forbidden = false,
  });

  final List<Invoice> items;
  final int total;
  final InvoicesQuery query;
  final bool loading;
  final bool loadingMore;
  final AppFailure? failure;
  final AppFailure? moreFailure;
  final bool forbidden;

  bool get hasMore => items.length < total;
  bool get loadingFirstPage => loading && items.isEmpty;
  String? get errorMessage => failure?.message;
  String? get footerErrorMessage => moreFailure?.message;
}

final invoicesControllerProvider = NotifierProvider<InvoicesController, InvoicesState>(
  InvoicesController.new,
);

/// The invoices list of design/03 (S2.5): search, the status and payment chips,
/// and the same paging rule as the other lists.
final class InvoicesController extends Notifier<InvoicesState> {
  static const int pageSize = 20;

  int _generation = 0;
  bool _bootPending = false;

  @override
  InvoicesState build() {
    _bootPending = true;
    Future<void>.microtask(() async {
      _bootPending = false;
      if (!ref.mounted) return;
      await refresh();
    });
    return const InvoicesState(loading: true);
  }

  /// Folds a deep link's customer or order into the lookups.
  ///
  /// The route is the source of truth for the scope: entering
  /// `/sales/invoices` without parameters clears the customer or order a
  /// previous visit left behind, so the list never hides invoices under a
  /// filter the URL no longer shows.
  void applyScope({String? customerId, String? orderId}) {
    final InvoicesQuery next = InvoicesQuery(
      search: state.query.search,
      status: state.query.status,
      paymentStatus: state.query.paymentStatus,
      customerId: customerId,
      orderId: orderId,
    );
    if (next == state.query) return;
    if (_bootPending) {
      state = InvoicesState(query: next, loading: true);
      return;
    }
    unawaited(refresh(query: next));
  }

  Future<void> refresh({InvoicesQuery? query}) async {
    final int generation = ++_generation;
    final InvoicesQuery effective = query ?? state.query;
    final bool sameQuery = effective == state.query;
    state = InvoicesState(
      query: effective,
      items: sameQuery ? state.items : const <Invoice>[],
      total: sameQuery ? state.total : 0,
      loading: true,
    );
    try {
      final InvoicePage page = await ref
          .read(invoicesRepositoryProvider)
          .list(
            search: effective.search,
            status: effective.status,
            paymentStatus: effective.paymentStatus,
            customerId: effective.customerId,
            orderId: effective.orderId,
            limit: pageSize,
          );
      if (!ref.mounted || generation != _generation) return;
      state = InvoicesState(items: page.invoices, total: page.total, query: effective);
    } on ForbiddenFailure {
      if (!ref.mounted || generation != _generation) return;
      state = InvoicesState(query: effective, forbidden: true);
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = InvoicesState(query: effective, failure: failure);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      ref
          .read(loggerProvider)
          .log(LogLevel.error, 'could not read the invoices', error: error, stackTrace: stackTrace);
      state = InvoicesState(
        query: effective,
        failure: UnknownFailure(cause: error),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final int generation = _generation;
    final InvoicesQuery query = state.query;
    state = InvoicesState(items: state.items, total: state.total, query: query, loadingMore: true);
    try {
      final InvoicePage page = await ref
          .read(invoicesRepositoryProvider)
          .list(
            search: query.search,
            status: query.status,
            paymentStatus: query.paymentStatus,
            customerId: query.customerId,
            orderId: query.orderId,
            limit: pageSize,
            offset: state.items.length,
          );
      if (!ref.mounted || generation != _generation) return;
      state = InvoicesState(
        items: <Invoice>[...state.items, ...page.invoices],
        total: page.total,
        query: query,
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = InvoicesState(
        items: state.items,
        total: state.total,
        query: query,
        moreFailure: failure,
      );
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _generation) return;
      ref
          .read(loggerProvider)
          .log(
            LogLevel.error,
            'could not read the next page of invoices',
            error: error,
            stackTrace: stackTrace,
          );
      state = InvoicesState(
        items: state.items,
        total: state.total,
        query: query,
        moreFailure: UnknownFailure(cause: error),
      );
    }
  }

  /// The chips report `status:<WIRE>` and `payment:<WIRE>` in one request.
  void applyFilters(Set<String> ids) {
    InvoiceStatus? status;
    InvoicePaymentStatus? payment;
    for (final id in ids) {
      if (id.startsWith('status:')) {
        status = InvoiceStatus.tryParse(id.substring('status:'.length));
      } else if (id.startsWith('payment:')) {
        payment = _paymentStatus(id.substring('payment:'.length));
      }
    }
    unawaited(
      refresh(
        query: InvoicesQuery(
          search: state.query.search,
          status: status,
          paymentStatus: payment,
          customerId: state.query.customerId,
          orderId: state.query.orderId,
        ),
      ),
    );
  }

  void search(String text) => unawaited(refresh(query: state.query.withSearch(text.trim())));

  static InvoicePaymentStatus? _paymentStatus(String wire) {
    for (final status in InvoicePaymentStatus.values) {
      if (status.wireName == wire) return status;
    }
    return null;
  }
}

/// One invoice with its lines; a write re-reads it.
final invoiceProvider = FutureProvider.autoDispose.family<Invoice, String>((ref, invoiceId) {
  return ref.watch(invoicesRepositoryProvider).get(invoiceId);
});

/// Reads one invoice straight from the source, for the confirming poller.
typedef InvoiceLookup = Future<Invoice> Function(String invoiceId);

final invoiceLookupProvider = Provider<InvoiceLookup>((ref) {
  return ref.watch(invoicesRepositoryProvider).get;
});

/// Searches the confirmed invoices the return form can pick.
typedef ConfirmedInvoiceSearch = Future<List<Invoice>> Function(String term);

final confirmedInvoiceSearchProvider = Provider<ConfirmedInvoiceSearch>((ref) {
  final InvoicesSource source = ref.watch(invoicesRepositoryProvider);
  return (String term) async {
    final InvoicePage page = await source.list(
      search: term.trim(),
      status: InvoiceStatus.confirmed,
      limit: 20,
    );
    return page.invoices;
  };
});

/// Reads the confirmed, not fully paid invoices a manual allocation can settle.
typedef OpenInvoiceLookup = Future<List<Invoice>> Function(String customerId);

final openInvoiceLookupProvider = Provider<OpenInvoiceLookup>((ref) {
  final InvoicesSource source = ref.watch(invoicesRepositoryProvider);
  return (String customerId) async {
    final InvoicePage page = await source.list(
      customerId: customerId,
      status: InvoiceStatus.confirmed,
      limit: 50,
    );
    return <Invoice>[
      for (final invoice in page.invoices)
        if (invoice.paymentStatus != InvoicePaymentStatus.paid) invoice,
    ];
  };
});

/// The create, with the caller's key.
final class InvoiceWrites {
  InvoiceWrites(this._ref);

  final Ref _ref;

  Future<Invoice> create(InvoiceDraft draft, {required String idempotencyKey}) async {
    final Invoice invoice = await _ref
        .read(invoicesRepositoryProvider)
        .create(draft, idempotencyKey: idempotencyKey);
    unawaited(_ref.read(invoicesControllerProvider.notifier).refresh());
    return invoice;
  }
}

final invoiceWritesProvider = Provider<InvoiceWrites>(InvoiceWrites.new);
