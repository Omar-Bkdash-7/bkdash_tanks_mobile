/// The home action queue (design 02): what is waiting for this account.
///
/// Each count is its own call, so one slow or refused section leaves the other
/// counts visible instead of blanking the queue. A null count means "not read"
/// — the row is hidden, not shown as zero.
library;

final class HomeQueue {
  const HomeQueue({this.orders, this.customers, this.drafts});

  const HomeQueue.empty() : orders = null, customers = null, drafts = null;

  /// Orders in `REQUESTED`, waiting for a staff decision.
  final int? orders;

  /// Customers in `PENDING_APPROVAL`, waiting for approval.
  final int? customers;

  /// Invoice drafts that were started and not confirmed.
  final int? drafts;

  /// True when no count could be read at all.
  bool get isEmpty => orders == null && customers == null && drafts == null;
}
