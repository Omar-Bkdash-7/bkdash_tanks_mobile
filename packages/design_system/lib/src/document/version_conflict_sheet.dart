import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';

import '../tokens/bkd_colors.dart';
import '../tokens/bkd_tokens.dart';
import '../widgets/dialogs.dart';

/// What the user chose in the 409 conflict sheet.
enum BkdConflictChoice {
  /// Reload the server version and drop the local edits.
  reload,

  /// Reload and re-apply the edits that still apply.
  reloadAndReapply,
}

/// The server facts and local edits a conflict sheet needs.
@immutable
final class BkdVersionConflict {
  const BkdVersionConflict({
    this.serverVersion,
    this.localVersion,
    this.changedBy,
    this.changedAtLabel,
    this.reapplicableEdits = const <String>[],
    this.droppedEdits = const <String>[],
    this.message,
  });

  /// The version the server now holds.
  final int? serverVersion;

  /// The version the local form was editing.
  final int? localVersion;

  /// Who saved the newer version, when the server says.
  final String? changedBy;

  /// A preformatted business time for the newer save.
  final String? changedAtLabel;

  /// Local edits that can be applied on top of the server version.
  final List<String> reapplicableEdits;

  /// Local edits whose target no longer exists or no longer matches.
  final List<String> droppedEdits;

  /// The server's own explanation, when it sent one.
  final String? message;
}

/// design/08's 409 flow: explain what changed, never blind-overwrite.
///
/// Returns the chosen resolution, or `null` when the user keeps editing without
/// reloading. The caller is responsible for the actual reload and re-apply; the
/// sheet never mutates the document.
Future<BkdConflictChoice?> showBkdVersionConflictSheet({
  required BuildContext context,
  required BkdVersionConflict conflict,
}) {
  return showBkdBottomSheet<BkdConflictChoice>(
    context: context,
    builder: (context) => _VersionConflictSheet(conflict: conflict),
  );
}

class _VersionConflictSheet extends StatelessWidget {
  const _VersionConflictSheet({required this.conflict});

  final BkdVersionConflict conflict;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = BkdColors.of(context);
    final canReapply = conflict.reapplicableEdits.isNotEmpty;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: colors.warningContainer, shape: BoxShape.circle),
                  child: Icon(Icons.merge_type, color: colors.onWarningContainer),
                ),
                const SizedBox(width: BkdSpacing.sm),
                Expanded(
                  child: Text(l10n.document_conflictTitle, style: theme.textTheme.titleLarge),
                ),
              ],
            ),
            const SizedBox(height: BkdSpacing.sm),
            Text(
              conflict.message ?? l10n.document_conflictBody,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (conflict.changedBy != null ||
                conflict.serverVersion != null ||
                conflict.changedAtLabel != null) ...[
              const SizedBox(height: BkdSpacing.md),
              _FactRow(label: l10n.document_conflictChangedBy, value: conflict.changedBy),
              _FactRow(
                label: l10n.document_conflictVersion,
                value: switch ((conflict.localVersion, conflict.serverVersion)) {
                  (final local?, final server?) => '$local → $server',
                  (_, final server?) => '$server',
                  _ => null,
                },
              ),
              _FactRow(label: null, value: conflict.changedAtLabel),
            ],
            if (canReapply) ...[
              const SizedBox(height: BkdSpacing.md),
              _EditGroup(
                title: l10n.document_conflictLocalEdits,
                edits: conflict.reapplicableEdits,
                icon: Icons.check_circle_outline,
                color: colors.success,
              ),
            ],
            if (conflict.droppedEdits.isNotEmpty) ...[
              const SizedBox(height: BkdSpacing.md),
              _EditGroup(
                title: l10n.document_conflictDroppedEdits,
                edits: conflict.droppedEdits,
                icon: Icons.cancel_outlined,
                color: colors.warning,
              ),
            ],
            const SizedBox(height: BkdSpacing.lg),
            if (canReapply)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(BkdConflictChoice.reloadAndReapply),
                  child: Text(l10n.document_conflictReapply),
                ),
              ),
            if (canReapply) const SizedBox(height: BkdSpacing.xs),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(BkdConflictChoice.reload),
                child: Text(l10n.document_conflictReload),
              ),
            ),
            const SizedBox(height: BkdSpacing.xxs),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.document_conflictKeepEditing),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.label, required this.value});

  final String? label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(
              label!,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(width: BkdSpacing.xs),
          ],
          Expanded(child: Text(value!, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _EditGroup extends StatelessWidget {
  const _EditGroup({
    required this.title,
    required this.edits,
    required this.icon,
    required this.color,
  });

  final String title;
  final List<String> edits;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: BkdSpacing.xxs),
        for (final edit in edits)
          Padding(
            padding: const EdgeInsets.only(bottom: BkdSpacing.xxs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: BkdSpacing.xs),
                Expanded(child: Text(edit, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}
