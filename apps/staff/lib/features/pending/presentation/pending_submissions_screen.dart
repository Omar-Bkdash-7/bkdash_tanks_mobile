import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/pending_submissions_controller.dart';

/// The persisted tray of unresolved money postings.
///
/// The status check and the keyed retry are seams: the document feature that
/// owns the endpoint provides them, so this screen never invents a local
/// "verified". Discard is available only after a check marked the posting
/// resolved, exactly as design/08 requires.
class PendingSubmissionsScreen extends ConsumerStatefulWidget {
  const PendingSubmissionsScreen({super.key});

  @override
  ConsumerState<PendingSubmissionsScreen> createState() => _PendingSubmissionsScreenState();
}

class _PendingSubmissionsScreenState extends ConsumerState<PendingSubmissionsScreen> {
  String? _checkingId;

  Future<void> _check(BkdPendingSubmission submission) async {
    final check = ref.read(pendingStatusCheckProvider);
    if (check == null) return;
    setState(() => _checkingId = submission.id);
    try {
      final resolved = await check(submission);
      if (!mounted) return;
      if (resolved) {
        await ref.read(pendingSubmissionsProvider.notifier).markVerified(submission.id);
      }
    } on Object {
      if (!mounted) return;
      _snack(AppLocalizations.of(context).document_pendingCheckFailed);
    } finally {
      if (mounted) setState(() => _checkingId = null);
    }
  }

  Future<void> _retry(BkdPendingSubmission submission) async {
    final retry = ref.read(pendingRetryProvider);
    if (retry == null) return;
    try {
      await retry(submission);
      if (!mounted) return;
      await ref.read(pendingSubmissionsProvider.notifier).markVerified(submission.id);
    } on Object {
      if (!mounted) return;
      _snack(AppLocalizations.of(context).document_pendingRetryFailed);
    }
  }

  Future<void> _discard(BkdPendingSubmission submission) async {
    await ref.read(pendingSubmissionsProvider.notifier).remove(submission.id);
    if (!mounted) return;
    _snack(AppLocalizations.of(context).document_pendingDiscarded);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(pendingSubmissionsProvider);
    final canCheck = ref.watch(pendingStatusCheckProvider) != null;
    final canRetry = ref.watch(pendingRetryProvider) != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.document_pendingTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              child: BkdPendingSubmissionsTray(
                items: items,
                checkingId: _checkingId,
                onCheck: canCheck ? _check : null,
                onRetry: canRetry ? _retry : null,
                onDiscard: _discard,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
