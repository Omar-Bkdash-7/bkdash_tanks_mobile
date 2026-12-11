import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../pending/application/pending_submissions_controller.dart';
import '../domain/invoice.dart';
import 'invoices_controller.dart';

/// The confirm and the cancel of S2.6, with the pending-submission tray.
///
/// design/08: one key per user intent, the posting is stored before the request
/// leaves the device, and the record is dropped only when the server answered.
/// A timeout therefore leaves a record the tray can check or retry with the same
/// key, instead of a second debt.
final class InvoiceTransitions {
  InvoiceTransitions(this._ref);

  final Ref _ref;

  /// The tray id of one invoice's confirm; a retry replaces the same record.
  static String pendingId(String invoiceId) => 'invoice-confirm:$invoiceId';

  /// The invoice id inside a tray id, or null for another document's record.
  static String? invoiceIdOf(String pendingId) {
    const String prefix = 'invoice-confirm:';
    if (!pendingId.startsWith(prefix)) return null;
    final String id = pendingId.substring(prefix.length);
    return id.isEmpty ? null : id;
  }

  Future<Invoice> confirm(
    String invoiceId, {
    required String title,
    String? amountLabel,
    bool overrideCredit = false,
    int? expectedVersion,
    required String idempotencyKey,
  }) async {
    await _track(invoiceId, idempotencyKey, title, amountLabel);
    try {
      final Invoice invoice = await _ref
          .read(invoicesRepositoryProvider)
          .confirm(
            invoiceId,
            overrideCredit: overrideCredit,
            expectedVersion: expectedVersion,
            idempotencyKey: idempotencyKey,
          );
      await _resolve(invoiceId);
      _after(invoiceId);
      return invoice;
    } on AppFailure catch (failure) {
      if (_serverRefused(failure)) {
        // The server answered and the posting never left the queue, so there is
        // nothing for the tray to check or retry.
        await _resolve(invoiceId);
        _after(invoiceId);
      }
      rethrow;
    }
  }

  Future<Invoice> cancel(
    String invoiceId, {
    String? reason,
    int? expectedVersion,
    required String idempotencyKey,
  }) async {
    final Invoice invoice = await _ref
        .read(invoicesRepositoryProvider)
        .cancel(
          invoiceId,
          reason: reason,
          expectedVersion: expectedVersion,
          idempotencyKey: idempotencyKey,
        );
    _after(invoiceId);
    return invoice;
  }

  Future<void> _track(String invoiceId, String idempotencyKey, String title, String? amountLabel) {
    return _ref
        .read(pendingSubmissionsProvider.notifier)
        .track(
          BkdPendingSubmission(
            id: pendingId(invoiceId),
            idempotencyKey: idempotencyKey,
            title: title,
            subtitle: amountLabel,
            createdAt: _ref.read(clockProvider).now(),
          ),
        );
  }

  Future<void> _resolve(String invoiceId) {
    return _ref.read(pendingSubmissionsProvider.notifier).remove(pendingId(invoiceId));
  }

  void _after(String invoiceId) {
    _ref.invalidate(invoiceProvider(invoiceId));
    _ref.read(invoicesControllerProvider.notifier).refresh();
  }
}

/// Whether the server refused the exact posting, so no confirm can still be in
/// flight for this key.
///
/// A timeout, a lost network, a 5xx, an expired session, a rate limit or an
/// already-processing saga leave the question open: the request may have been
/// applied before the client saw the failure. Those failures keep the tray
/// record for the status check or a keyed retry.
bool _serverRefused(AppFailure failure) => switch (failure) {
  ForbiddenFailure() ||
  NotFoundFailure() ||
  ValidationFailure() ||
  BusinessFailure() ||
  ConflictFailure(reason: ConflictReason.versionConflict) => true,
  _ => false,
};

final invoiceTransitionsProvider = Provider<InvoiceTransitions>(InvoiceTransitions.new);

/// Registers the invoice seams in the tray's registry; the app root watches it,
/// so the tray works before any invoice screen was opened.
final invoicePendingHandlersProvider = Provider<void>((ref) {
  pendingHandlerRegistry.statusCheck = (submission) => invoicePendingStatusCheck(ref, submission);
  pendingHandlerRegistry.retry = (submission) => invoicePendingRetry(ref, submission);
  ref.onDispose(() {
    pendingHandlerRegistry
      ..statusCheck = null
      ..retry = null;
  });
});

/// The tray's status check for an invoice confirm: resolved once the saga
/// reached a terminal state.
///
/// `DRAFT` is not terminal: a timed-out request may simply not have arrived,
/// and the tray keeps its retry. `CONFIRMING` is the saga still running, so the
/// check is worth repeating later.
Future<bool> invoicePendingStatusCheck(Ref ref, BkdPendingSubmission submission) async {
  final String? invoiceId = InvoiceTransitions.invoiceIdOf(submission.id);
  if (invoiceId == null) return false;
  final Invoice invoice = await ref.read(invoicesRepositoryProvider).get(invoiceId);
  return switch (invoice.status) {
    InvoiceStatus.confirmed || InvoiceStatus.rejected || InvoiceStatus.cancelled => true,
    InvoiceStatus.draft || InvoiceStatus.confirming => false,
  };
}

/// The tray's retry: the same confirm with the stored key.
///
/// The transition stores the posting again before the replay leaves the
/// device, so a second timeout keeps the record, and a success refreshes the
/// invoice and the list exactly like the original tap.
Future<void> invoicePendingRetry(Ref ref, BkdPendingSubmission submission) async {
  final String? invoiceId = InvoiceTransitions.invoiceIdOf(submission.id);
  if (invoiceId == null) return;
  await ref
      .read(invoiceTransitionsProvider)
      .confirm(
        invoiceId,
        title: submission.title,
        amountLabel: submission.amountLabel,
        idempotencyKey: submission.idempotencyKey,
      );
}
