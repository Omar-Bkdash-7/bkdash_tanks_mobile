import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../application/item_writes.dart';
import '../domain/item_write.dart';
import '../domain/stock.dart';

/// The actions of one item: edit, archive, and nothing else.
///
/// Archiving is offered behind a confirmation because it removes the item from
/// every picker; the ledger keeps its history either way (design/04).
Future<void> showItemActions({
  required BuildContext context,
  required WidgetRef ref,
  required String itemId,
  required ItemIdentity identity,
  required StockBalance row,
}) async {
  final l10n = AppLocalizations.of(context);
  final choice = await showBkdBottomSheet<String>(
    context: context,
    builder: (context) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ListTile(
              key: const Key('item_edit'),
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.common_actionEdit),
              onTap: () => Navigator.of(context).pop('edit'),
            ),
            ListTile(
              key: const Key('item_archive'),
              leading: const Icon(Icons.archive_outlined),
              title: Text(l10n.inventory_itemArchive),
              subtitle: Text(l10n.inventory_itemArchiveBody),
              onTap: () => Navigator.of(context).pop('archive'),
            ),
          ],
        ),
      ),
    ),
  );

  if (choice == 'edit') {
    if (!context.mounted) return;
    unawaited(context.push(AppRoutes.itemEdit(itemId), extra: row));
    return;
  }
  if (choice != 'archive' || !context.mounted) return;

  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.inventory_itemArchive),
      content: Text(l10n.inventory_itemArchiveConfirm(identity.name)),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.common_actionCancel),
        ),
        FilledButton(
          key: const Key('item_archive_confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.inventory_itemArchive),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final BkdIdempotentIntent intent = BkdIdempotentIntent();
  try {
    await ref.read(itemWritesProvider).archive(itemId, idempotencyKey: intent.key);
    if (!context.mounted) return;
    BkdSnackBars.success(context, l10n.inventory_itemArchived);
    context.go(AppRoutes.inventory);
  } on AppFailure catch (failure) {
    if (!context.mounted) return;
    BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
  }
}
