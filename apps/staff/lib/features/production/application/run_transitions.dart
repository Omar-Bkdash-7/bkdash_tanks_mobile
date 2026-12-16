import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../pending/application/pending_submissions_controller.dart';
import '../domain/production_run.dart';
import 'runs_controller.dart';

/// The completion of S6.3, the one transition that posts stock.
///
/// design/08: one key per user intent, the posting is stored before the request
/// leaves the device, and the record is dropped only when the server answered.
/// A timeout therefore leaves a record the tray can check or retry with the
/// same key, instead of a second posting.
final class RunCompletions {
  RunCompletions(this._ref);

  final Ref _ref;

  /// The tray id of one run's completion; a retry replaces the same record.
  static String pendingId(String runId) => 'production-complete:$runId';

  /// The run id inside a tray id, or null for another document's record.
  static String? runIdOf(String pendingId) {
    const String prefix = 'production-complete:';
    if (!pendingId.startsWith(prefix)) return null;
    final String id = pendingId.substring(prefix.length);
    return id.isEmpty ? null : id;
  }

  Future<ProductionRun> complete(
    ProductionRun run,
    RunCompletion completion, {
    required String idempotencyKey,
  }) async {
    await _track(run, idempotencyKey);
    try {
      final ProductionRun completed = await _ref
          .read(productionRunsRepositoryProvider)
          .complete(run.runId, completion, idempotencyKey: idempotencyKey);
      await _resolve(run.runId);
      _after(run.runId);
      return completed;
    } on AppFailure catch (failure) {
      if (_serverRefused(failure)) {
        await _resolve(run.runId);
        _after(run.runId);
      }
      rethrow;
    }
  }

  Future<void> _track(ProductionRun run, String idempotencyKey) {
    return _ref
        .read(pendingSubmissionsProvider.notifier)
        .track(
          BkdPendingSubmission(
            id: pendingId(run.runId),
            idempotencyKey: idempotencyKey,
            title: run.runNo,
            subtitle: run.outputs.isEmpty ? null : run.outputs.first.itemName,
            createdAt: _ref.read(clockProvider).now(),
          ),
        );
  }

  Future<void> _resolve(String runId) {
    return _ref.read(pendingSubmissionsProvider.notifier).remove(pendingId(runId));
  }

  void _after(String runId) {
    _ref.invalidate(runProvider(runId));
    unawaited(_ref.read(runsControllerProvider.notifier).refresh());
  }
}

/// Whether the server refused the exact posting, so no completion can still be
/// in flight for this key.
bool _serverRefused(AppFailure failure) => switch (failure) {
  ForbiddenFailure() ||
  NotFoundFailure() ||
  ValidationFailure() ||
  BusinessFailure() ||
  ConflictFailure(reason: ConflictReason.versionConflict) => true,
  _ => false,
};

final runCompletionsProvider = Provider<RunCompletions>(RunCompletions.new);

/// Registers the run completion in the tray's registry; the app root watches
/// it, so the tray works before any run screen was opened.
///
/// The registry holds one handler pair, and the purchase invoice confirm
/// already filled it. This provider keeps that pair and dispatches by the tray
/// id's prefix, so every document keeps its own check and retry; a dispose puts
/// the purchase pair back exactly as it was.
final runPendingHandlersProvider = Provider<void>((ref) {
  final PendingStatusCheck? purchaseCheck = pendingHandlerRegistry.statusCheck;
  final PendingRetry? purchaseRetry = pendingHandlerRegistry.retry;

  pendingHandlerRegistry.statusCheck = (submission) {
    if (RunCompletions.runIdOf(submission.id) != null) {
      return _pendingStatusCheck(ref, submission);
    }
    return purchaseCheck?.call(submission) ?? Future<bool>.value(false);
  };
  pendingHandlerRegistry.retry = (submission) {
    if (RunCompletions.runIdOf(submission.id) != null) {
      return _pendingRetry(ref, submission);
    }
    return purchaseRetry?.call(submission) ?? Future<void>.value();
  };
  ref.onDispose(() {
    pendingHandlerRegistry
      ..statusCheck = purchaseCheck
      ..retry = purchaseRetry;
  });
});

/// The tray's status check: resolved once the run reached a terminal state.
Future<bool> _pendingStatusCheck(Ref ref, BkdPendingSubmission submission) async {
  final String? runId = RunCompletions.runIdOf(submission.id);
  if (runId == null) return false;
  final ProductionRun run = await ref.read(productionRunsRepositoryProvider).get(runId);
  return switch (run.status) {
    RunStatus.completed || RunStatus.cancelled || RunStatus.reversed => true,
    RunStatus.planned || RunStatus.inProgress => false,
  };
}

/// The tray's retry: the same completion with the stored key.
Future<void> _pendingRetry(Ref ref, BkdPendingSubmission submission) async {
  final String? runId = RunCompletions.runIdOf(submission.id);
  if (runId == null) return;
  final ProductionRun run = await ref.read(productionRunsRepositoryProvider).get(runId);
  await ref
      .read(runCompletionsProvider)
      .complete(run, const RunCompletion(), idempotencyKey: submission.idempotencyKey);
}
