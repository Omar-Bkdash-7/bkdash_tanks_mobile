import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/boms_controller.dart';
import '../domain/bom.dart';
import 'production_labels.dart';

/// One recipe (S6.2): its finished item, its components and the activate and
/// edit actions a draft allows.
class BomDetailScreen extends ConsumerWidget {
  const BomDetailScreen({super.key, required this.bomId});

  final String bomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<Bom> bom = ref.watch(bomProvider(bomId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bom_title)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: switch (bom) {
              AsyncData<Bom>(:final value) => _Body(bom: value),
              AsyncError<Bom>(:final error) => Padding(
                padding: const EdgeInsets.all(BkdSpacing.lg),
                child: BkdAsyncView<Bom>(
                  state: error is ForbiddenFailure
                      ? const BkdAsyncForbidden<Bom>()
                      : BkdAsyncFailure<Bom>(
                          error is AppFailure ? error : const UnknownFailure(),
                          onRetry: () => ref.invalidate(bomProvider(bomId)),
                        ),
                  builder: (context, value) => const SizedBox.shrink(),
                ),
              ),
              _ => const BkdSkeletonList(itemCount: 6),
            },
          ),
        ),
      ),
    );
  }
}

final class _Body extends ConsumerStatefulWidget {
  const _Body({required this.bom});

  final Bom bom;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  final BkdIdempotentIntent _activateIntent = BkdIdempotentIntent();
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Bom bom = widget.bom;
    final bool canWrite = ref.watch(permissionsProvider)?.can(Permission.productionWrite) ?? false;

    return ListView(
      padding: const EdgeInsets.all(BkdSpacing.md),
      children: <Widget>[
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      bom.name ?? bom.itemName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  BkdStatusChip(
                    label: bomStatusLabel(l10n, bom.status),
                    tone: bomStatusTone(bom.status),
                  ),
                ],
              ),
              const SizedBox(height: BkdSpacing.sm),
              BkdKeyValueRow(
                label: l10n.bom_finishedItem,
                value: '${bom.itemName} (${bom.itemSku})',
              ),
              BkdKeyValueRow(label: l10n.bom_version, value: '${bom.version}'),
              if (bom.activatedAt case final String activatedAt)
                BkdKeyValueRow(label: l10n.bom_activatedAt, value: activatedAt),
              if (bom.notes case final String notes)
                BkdKeyValueRow(label: l10n.bom_notes, value: notes),
            ],
          ),
        ),
        BkdSectionHeader(title: l10n.bom_components),
        BkdCard(
          child: Column(
            children: <Widget>[
              for (final line in bom.lines)
                BkdListTile(
                  key: Key('bom_line_${line.lineId}'),
                  title: line.materialName,
                  subtitle:
                      '${line.materialSku} · '
                      '${line.quantityPerUnit} ${line.unitCode}'
                      '${_isZero(line.wastePercent) ? '' : ' · ${line.wastePercent}%'}',
                ),
            ],
          ),
        ),
        if (canWrite && bom.isDraft) ...<Widget>[
          const SizedBox(height: BkdSpacing.lg),
          BkdButton(
            key: const Key('bom_edit'),
            label: l10n.bom_edit,
            icon: Icons.edit_outlined,
            variant: BkdButtonVariant.secondary,
            expand: true,
            onPressed: _busy ? null : () => context.push(AppRoutes.bomEdit(bom.bomId)),
          ),
          const SizedBox(height: BkdSpacing.xs),
          BkdButton(
            key: const Key('bom_activate'),
            label: l10n.bom_activate,
            icon: Icons.play_circle_outline,
            expand: true,
            onPressed: _busy ? null : _activate,
          ),
        ],
      ],
    );
  }

  /// Activates after one question: the previous active recipe is archived, so
  /// the tap is not a silent change to what the next run consumes.
  Future<void> _activate() async {
    final l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.bom_activateTitle),
        content: Text(l10n.bom_activateBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.bom_cancel),
          ),
          TextButton(
            key: const Key('bom_activate_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.bom_confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await _activateIntent.run((key) {
        return ref.read(bomWritesProvider).activate(widget.bom.bomId, idempotencyKey: key);
      });
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.bom_activated);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      );
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.error_unexpected);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

bool _isZero(String value) => Decimal.tryParse(value) == Decimal.zero;
