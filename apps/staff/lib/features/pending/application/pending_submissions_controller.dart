import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/pending_submission_store.dart';

/// The platform store of the pending-submission tray; a test overrides it with
/// an in-memory one.
final pendingSubmissionStoreProvider = Provider<PendingSubmissionStore>((ref) {
  return SharedPreferencesPendingSubmissionStore();
});

/// Checks whether a possibly-timed-out posting reached the server.
///
/// The first money document supplies the real implementation together with its
/// status endpoint; until then the tray renders the check action disabled
/// instead of pretending a local answer is a server answer. `true` means the
/// posting is resolved and may be discarded.
typedef PendingStatusCheck = Future<bool> Function(BkdPendingSubmission submission);

/// Replays a stored posting with its original key.
///
/// The same seam as [PendingStatusCheck]: the document feature that owns the
/// endpoint provides it, and a test overrides it with a fake.
typedef PendingRetry = Future<void> Function(BkdPendingSubmission submission);

/// The handlers the feature that owns the endpoint registers at startup.
///
/// It is a plain object, not a provider, so the app root can fill it once and a
/// test can still override the two providers below without a second override.
final class PendingHandlerRegistry {
  PendingStatusCheck? statusCheck;
  PendingRetry? retry;
}

final pendingHandlerRegistry = PendingHandlerRegistry();

final pendingStatusCheckProvider = Provider<PendingStatusCheck?>(
  (ref) => pendingHandlerRegistry.statusCheck,
);
final pendingRetryProvider = Provider<PendingRetry?>((ref) => pendingHandlerRegistry.retry);

/// The unresolved money postings, newest first.
final pendingSubmissionsProvider =
    NotifierProvider<PendingSubmissionsController, List<BkdPendingSubmission>>(
      PendingSubmissionsController.new,
    );

/// Keeps the tray in memory and on disk.
///
/// Every mutation writes the whole array under one key before the UI settles;
/// a failed write is logged, not thrown, because the posting has already left
/// the device and the in-memory tray is still more useful than a crash.
final class PendingSubmissionsController extends Notifier<List<BkdPendingSubmission>> {
  @override
  List<BkdPendingSubmission> build() => const <BkdPendingSubmission>[];

  /// Reads the stored tray. A storage failure keeps the empty state and is
  /// logged; it never blocks the launch.
  Future<void> load() async {
    try {
      state = await ref.read(pendingSubmissionStoreProvider).read();
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'could not read the pending submissions; the tray starts empty',
            error: error,
            stackTrace: stackTrace,
          );
    }
  }

  /// Adds a posting, replacing an older record with the same id.
  ///
  /// Called before the request leaves the device, so the key survives a
  /// timeout, a process kill or a lost network.
  Future<void> track(BkdPendingSubmission submission) {
    return _write(<BkdPendingSubmission>[
      submission,
      ...state.where((item) => item.id != submission.id),
    ]);
  }

  /// Marks [id] resolved after a status check found it.
  Future<void> markVerified(String id) {
    return _write(<BkdPendingSubmission>[
      for (final item in state)
        if (item.id == id) item.copyWith(verified: true) else item,
    ]);
  }

  /// Drops [id] after the user discarded a verified posting.
  Future<void> remove(String id) {
    return _write(<BkdPendingSubmission>[
      for (final item in state)
        if (item.id != id) item,
    ]);
  }

  Future<void> clear() => _write(const <BkdPendingSubmission>[]);

  Future<void> _write(List<BkdPendingSubmission> next) async {
    state = List<BkdPendingSubmission>.unmodifiable(next);
    try {
      await ref.read(pendingSubmissionStoreProvider).write(next);
    } on Object catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .log(
            LogLevel.warning,
            'could not persist the pending submissions',
            error: error,
            stackTrace: stackTrace,
          );
    }
  }
}
