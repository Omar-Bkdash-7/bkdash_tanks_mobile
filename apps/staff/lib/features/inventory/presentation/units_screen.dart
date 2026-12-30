import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../application/item_writes.dart';
import '../application/reference_controller.dart';
import '../domain/item.dart';
import '../domain/item_write.dart';
import 'inventory_labels.dart';

/// The measurement units and the item types each one is offered for.
///
/// A clerk with `inventory:adjust` adds a unit or edits its name, kind and
/// item types. The code stays fixed because items reference it.
class UnitsScreen extends ConsumerWidget {
  const UnitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<List<MeasurementUnit>> units = ref.watch(measurementUnitsProvider);
    final bool canAdjust = ref.watch(permissionsProvider)?.can(Permission.inventoryAdjust) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inventory_unitsTitle)),
      floatingActionButton: canAdjust
          ? FloatingActionButton.extended(
              key: const Key('inventory_unit_new'),
              onPressed: () => showUnitForm(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l10n.inventory_unitNew),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: units.when(
              loading: () => const BkdSkeletonList(itemCount: 4),
              error: (error, _) => error is NetworkFailure
                  ? BkdOfflineState(onRetry: () => ref.invalidate(measurementUnitsProvider))
                  : BkdErrorState(
                      message: error is AppFailure ? error.message : null,
                      onRetry: () => ref.invalidate(measurementUnitsProvider),
                    ),
              data: (rows) => ListView(
                padding: const EdgeInsets.all(BkdSpacing.md),
                children: <Widget>[
                  Text(
                    l10n.inventory_unitsNote,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: BkdSpacing.sm),
                  if (rows.isEmpty)
                    BkdEmptyState(title: l10n.inventory_unitsTitle, icon: Icons.straighten_outlined)
                  else
                    for (final unit in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
                        child: _UnitCard(
                          unit: unit,
                          canAdjust: canAdjust,
                          onEdit: () => showUnitForm(context, ref, unit: unit),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({required this.unit, required this.canAdjust, required this.onEdit});

  final MeasurementUnit unit;
  final bool canAdjust;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final TextStyle? detailStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final String typesLabel = unit.itemTypes.isEmpty
        ? l10n.inventory_itemTypeAll
        : unit.itemTypes.map((type) => itemTypeLabel(l10n, type)).join(', ');

    return BkdCard(
      padding: EdgeInsets.zero,
      child: Padding(
        key: Key('unit_${unit.code}'),
        padding: const EdgeInsets.all(BkdSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(unit.label, style: theme.textTheme.titleMedium),
                  Text(
                    '${l10n.inventory_unitKind}: ${unitKindLabel(l10n, unit.kind)}',
                    key: Key('unit_kind_${unit.code}'),
                    style: detailStyle,
                  ),
                  Text(
                    '${l10n.inventory_itemTypes}: $typesLabel',
                    key: Key('unit_types_${unit.code}'),
                    style: detailStyle,
                  ),
                ],
              ),
            ),
            if (canAdjust)
              IconButton(
                key: Key('unit_edit_${unit.code}'),
                tooltip: l10n.inventory_unitEdit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: onEdit,
              ),
          ],
        ),
      ),
    );
  }
}

/// Creates a unit when [unit] is null, otherwise edits it.
Future<void> showUnitForm(BuildContext context, WidgetRef ref, {MeasurementUnit? unit}) async {
  final l10n = AppLocalizations.of(context);
  final _UnitDraft? draft = await showBkdBottomSheet<_UnitDraft>(
    context: context,
    builder: (context) => _UnitFormSheet(unit: unit),
  );
  if (draft == null || !context.mounted) return;

  final UnitWrites writes = ref.read(unitWritesProvider);
  try {
    if (unit == null) {
      await writes.create(
        UnitWrite(
          code: draft.code,
          name: draft.name,
          nameEn: draft.nameEn,
          kind: draft.kind,
          itemTypes: draft.itemTypes,
        ),
        idempotencyKey: BkdIdempotentIntent().key,
      );
      if (!context.mounted) return;
      BkdSnackBars.success(context, l10n.inventory_unitCreated);
    } else {
      await writes.update(
        unit.code,
        UnitUpdate(
          name: draft.name,
          nameEn: draft.nameEn,
          kind: draft.kind,
          itemTypes: draft.itemTypes,
        ),
        idempotencyKey: BkdIdempotentIntent().key,
      );
      if (!context.mounted) return;
      BkdSnackBars.success(context, l10n.inventory_unitUpdated);
    }
  } on AppFailure catch (failure) {
    if (!context.mounted) return;
    BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
  }
}

class _UnitDraft {
  const _UnitDraft({
    required this.code,
    required this.name,
    required this.nameEn,
    required this.kind,
    required this.itemTypes,
  });

  final String code;
  final String name;
  final String? nameEn;
  final UnitKind kind;
  final List<ItemType> itemTypes;
}

class _UnitFormSheet extends ConsumerStatefulWidget {
  const _UnitFormSheet({this.unit});

  final MeasurementUnit? unit;

  @override
  ConsumerState<_UnitFormSheet> createState() => _UnitFormSheetState();
}

class _UnitFormSheetState extends ConsumerState<_UnitFormSheet> {
  late final TextEditingController _code;
  late final TextEditingController _name;
  late final TextEditingController _nameEn;

  String? _codeError;
  String? _nameError;
  UnitKind _kind = UnitKind.count;
  late Set<ItemType> _itemTypes;

  MeasurementUnit? get _unit => widget.unit;

  @override
  void initState() {
    super.initState();
    final MeasurementUnit? unit = widget.unit;
    _code = TextEditingController(text: unit?.code ?? '');
    _name = TextEditingController(text: unit?.name ?? '');
    _nameEn = TextEditingController(text: unit?.nameEn ?? '');
    _kind = unit?.kind ?? UnitKind.count;
    _itemTypes = <ItemType>{...?unit?.itemTypes};
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _nameEn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(BkdSpacing.md, 0, BkdSpacing.md, BkdSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _unit == null ? l10n.inventory_unitNew : l10n.inventory_unitEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('unit_code'),
              controller: _code,
              label: l10n.inventory_unitCode,
              helperText: l10n.inventory_unitCodeHint,
              errorText: _codeError,
              enabled: _unit == null,
              autofocus: _unit == null,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9._-]')),
                LengthLimitingTextInputFormatter(10),
              ],
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('unit_name'),
              controller: _name,
              label: l10n.inventory_unitName,
              errorText: _nameError,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(40)],
            ),
            const SizedBox(height: BkdSpacing.sm),
            BkdTextField(
              key: const Key('unit_name_en'),
              controller: _nameEn,
              label: l10n.inventory_nameEn,
              inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(40)],
            ),
            const SizedBox(height: BkdSpacing.sm),
            Text(l10n.inventory_unitKind, style: theme.textTheme.labelLarge),
            const SizedBox(height: BkdSpacing.xxs),
            Wrap(
              spacing: BkdSpacing.xs,
              runSpacing: BkdSpacing.xxs,
              children: <Widget>[
                for (final kind in UnitKind.values)
                  ChoiceChip(
                    key: Key('unit_kind_${kind.wireName}'),
                    label: Text(unitKindLabel(l10n, kind)),
                    selected: _kind == kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
            const SizedBox(height: BkdSpacing.sm),
            Text(l10n.inventory_itemTypes, style: theme.textTheme.labelLarge),
            const SizedBox(height: BkdSpacing.xxs),
            Wrap(
              spacing: BkdSpacing.xs,
              runSpacing: BkdSpacing.xxs,
              children: <Widget>[
                for (final type in ItemType.values)
                  FilterChip(
                    key: Key('unit_type_${type.wireName}'),
                    label: Text(itemTypeLabel(l10n, type)),
                    selected: _itemTypes.contains(type),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _itemTypes.add(type);
                      } else {
                        _itemTypes.remove(type);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: BkdSpacing.xxs),
            Text(
              l10n.inventory_unitItemTypesHint,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: BkdSpacing.md),
            BkdButton(
              key: const Key('unit_save'),
              label: l10n.common_actionSave,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String code = _code.text.trim().toUpperCase();
    final String name = _name.text.trim();
    final String? nameEn = _nameEn.text.trim().isEmpty ? null : _nameEn.text.trim();

    final String? codeError = RegExp(r'^[A-Za-z0-9._-]{1,10}$').hasMatch(code)
        ? null
        : l10n.inventory_unitCodeInvalid;
    final String? nameError = name.isEmpty ? l10n.inventory_nameRequired : null;

    setState(() {
      _codeError = codeError;
      _nameError = nameError;
    });
    if (codeError != null || nameError != null) return;

    Navigator.of(context).pop(
      _UnitDraft(
        code: code,
        name: name,
        nameEn: nameEn,
        kind: _kind,
        itemTypes: <ItemType>[
          for (final type in ItemType.values)
            if (_itemTypes.contains(type)) type,
        ],
      ),
    );
  }
}
