import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../pending/application/pending_submissions_controller.dart';
import '../domain/purchase_invoice.dart';
import 'purchase_invoices_controller.dart';

/// The confirm, the cancel and the retry of S5.2.
///
/// design/08: one key per user intent, the posting is stored before the request
/// leaves the device, and the record is dropped only when the server answered.
/// A timeout therefore leaves a record the tray can check or retry with the same
/// key, instead of a second invoice.
final class PurchaseInvoiceTransitions {
  PurchaseInvoiceTransitions(this._ref);

  final Ref _ref;

  /// The tray id of one invoice's confirm; a retry replaces the same record.
  static String pendingId(String invoiceId) => 'purchase-confirm:$invoiceId';

  /// The invoice id inside a tray id, or null for another document's record.
  static String? invoiceIdOf(String pendingId) {
    const String prefix = 'purchase-confirm:';
    if (!pendingId.startsWith(prefix)) return null;
    final String id = pendingId.substring(prefix.length);
    return id.isEmpty ? null : id;
  }

  Future<PurchaseInvoice> confirm(
    String invoiceId, {
    required String title,
    String? amountLabel,
    required String idempotencyKey,
  }) async {
    await _track(invoiceId, idempotencyKey, title, amountLabel);
    try {
      final PurchaseInvoice invoice = await _ref
          .read(purchaseInvoicesRepositoryProvider)
          .confirm(invoiceId, idempotencyKey: idempotencyKey);
      await _resolve(invoiceId);
      _after(invoiceId);
      return invoice;
    } on AppFailure catch (failure) {
      if (_serverRefused(failure)) {
        await _resolve(invoiceId);
        _after(invoiceId);
      }
      rethrow;
    }
  }

  /// Cancel with the optional reason the gateway accepts. The pinned OpenAPI
  /// omits the body, but the route's schema is `{ reason?: string }` (max
  /// 2,000), and the cancellation is reversible only through the ledger, so the
  /// audit trail is worth carrying.
  Future<PurchaseInvoice> cancel(
    String invoiceId, {
    String? reason,
    required String idempotencyKey,
  }) async {
    final PurchaseInvoice invoice = await _ref
        .read(purchaseInvoicesRepositoryProvider)
        .cancel(invoiceId, reason: reason, idempotencyKey: idempotencyKey);
    _after(invoiceId);
    return invoice;
  }

  /// Republish a `FAILED` stock posting; the server answers 409 when nothing
  /// failed, which is a real answer, not a lost request.
  Future<PurchaseInvoice> retry(String invoiceId, {required String idempotencyKey}) async {
    final PurchaseInvoice invoice = await _ref
        .read(purchaseInvoicesRepositoryProvider)
        .retry(invoiceId, idempotencyKey: idempotencyKey);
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
    _ref.invalidate(purchaseInvoiceProvider(invoiceId));
    _ref.read(purchaseInvoicesControllerProvider.notifier).refresh();
  }
}

/// Whether the server refused the exact posting, so no confirm can still be in
/// flight for this key.
bool _serverRefused(AppFailure failure) => switch (failure) {
  ForbiddenFailure() ||
  NotFoundFailure() ||
  ValidationFailure() ||
  BusinessFailure() ||
  ConflictFailure(reason: ConflictReason.versionConflict) => true,
  _ => false,
};

final purchaseInvoiceTransitionsProvider = Provider<PurchaseInvoiceTransitions>(
  PurchaseInvoiceTransitions.new,
);

/// Registers the purchase seams in the tray's registry; the app root watches
/// it, so the tray works before any purchase screen was opened.
///
/// The registry holds one handler pair, and the sales invoice confirm already
/// filled it. This provider therefore keeps that pair and dispatches by the
/// tray id's prefix, so both documents keep their own check and retry; a
/// dispose puts the sales pair back exactly as it was.
final purchasePendingHandlersProvider = Provider<void>((ref) {
  final PendingStatusCheck? salesCheck = pendingHandlerRegistry.statusCheck;
  final PendingRetry? salesRetry = pendingHandlerRegistry.retry;

  pendingHandlerRegistry.statusCheck = (submission) {
    if (PurchaseInvoiceTransitions.invoiceIdOf(submission.id) != null) {
      return _pendingStatusCheck(ref, submission);
    }
    return salesCheck?.call(submission) ?? Future<bool>.value(false);
  };
  pendingHandlerRegistry.retry = (submission) {
    if (PurchaseInvoiceTransitions.invoiceIdOf(submission.id) != null) {
      return _pendingRetry(ref, submission);
    }
    return salesRetry?.call(submission) ?? Future<void>.value();
  };
  ref.onDispose(() {
    pendingHandlerRegistry
      ..statusCheck = salesCheck
      ..retry = salesRetry;
  });
});

/// The tray's status check: resolved once the saga reached a terminal state.
///
/// `DRAFT` is not terminal — a timed-out confirm may simply not have arrived —
/// and `PENDING` is the saga still working.
Future<bool> _pendingStatusCheck(Ref ref, BkdPendingSubmission submission) async {
  final String? invoiceId = PurchaseInvoiceTransitions.invoiceIdOf(submission.id);
  if (invoiceId == null) return false;
  final PurchaseInvoice invoice = await ref.read(purchaseInvoicesRepositoryProvider).get(invoiceId);
  return switch (invoice.status) {
    PurchaseInvoiceStatus.confirmed || PurchaseInvoiceStatus.cancelled => true,
    PurchaseInvoiceStatus.draft => false,
  };
}

/// The tray's retry: the same confirm with the stored key.
Future<void> _pendingRetry(Ref ref, BkdPendingSubmission submission) async {
  final String? invoiceId = PurchaseInvoiceTransitions.invoiceIdOf(submission.id);
  if (invoiceId == null) return;
  await ref
      .read(purchaseInvoiceTransitionsProvider)
      .confirm(
        invoiceId,
        title: submission.title,
        amountLabel: submission.amountLabel,
        idempotencyKey: submission.idempotencyKey,
      );
}
