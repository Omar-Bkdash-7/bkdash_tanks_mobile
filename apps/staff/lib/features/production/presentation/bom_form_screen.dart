import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../inventory/domain/item.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/boms_controller.dart';
import '../domain/bom.dart';
import 'item_picker_sheet.dart';

/// The create and edit form of S6.2.
///
/// A create names the finished item; an edit keeps it, because the update
/// route has no `itemId`. Both edit the components, and the form refuses a
/// duplicate component before the server does.
class BomFormScreen extends ConsumerWidget {
  const BomFormScreen({super.key, this.bomId});

  /// Null on the create route, the draft to edit otherwise.
  final String? bomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String? id = bomId;
    if (id == null) return const _Form(bom: null);

    final AsyncValue<Bom> bom = ref.watch(bomProvider(id));
    return switch (bom) {
      AsyncData<Bom>(:final value) => _Form(bom: value),
      AsyncError<Bom>(:final error) => Scaffold(
        appBar: AppBar(title: Text(l10n.bom_edit)),
        body: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: BkdAsyncView<Bom>(
            state: error is ForbiddenFailure
                ? const BkdAsyncForbidden<Bom>()
                : BkdAsyncFailure<Bom>(
                    error is AppFailure ? error : const UnknownFailure(),
                    onRetry: () => ref.invalidate(bomProvider(id)),
                  ),
            builder: (context, value) => const SizedBox.shrink(),
          ),
        ),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(l10n.bom_edit)),
        body: const BkdSkeletonList(itemCount: 6),
      ),
    };
  }
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

/// One editable component: an item, a quantity per finished unit and a waste
/// percentage.
final class _LineDraft {
  _LineDraft({
    required this.itemId,
    required this.itemName,
    required this.itemSku,
    required this.unitCode,
    String quantity = '',
    String waste = '',
  }) : quantity = TextEditingController(text: quantity),
       waste = TextEditingController(text: waste);

  factory _LineDraft.of(BomLine line) => _LineDraft(
    itemId: line.materialItemId,
    itemName: line.materialName,
    itemSku: line.materialSku,
    unitCode: line.unitCode,
    quantity: line.quantityPerUnit,
    waste: _isZero(line.wastePercent) ? '' : line.wastePercent,
  );

  final String itemId;
  final String itemName;
  final String itemSku;
  final String unitCode;
  final TextEditingController quantity;
  final TextEditingController waste;

  void dispose() {
    quantity.dispose();
    waste.dispose();
  }
}

final class _Form extends ConsumerStatefulWidget {
  const _Form({required this.bom});

  final Bom? bom;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _name = TextEditingController(text: widget.bom?.name);
  late final TextEditingController _notes = TextEditingController(text: widget.bom?.notes);
  late final List<_LineDraft> _lines = <_LineDraft>[
    for (final line in widget.bom?.lines ?? const <BomLine>[]) _LineDraft.of(line),
  ];

  String? _itemId;
  String? _itemName;
  String? _itemSku;

  bool get _isEdit => widget.bom != null;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool canWrite = ref.watch(permissionsProvider)?.can(Permission.productionWrite) ?? false;
    // Only drafts are editable; an active/archived recipe opened directly on
    // the edit route is read-only instead of failing at the server.
    final bool canEdit = canWrite && (!_isEdit || widget.bom!.isDraft);
    final String itemLabel = _isEdit
        ? '${widget.bom!.itemName} (${widget.bom!.itemSku})'
        : _itemName == null
        ? l10n.bom_needItem
        : '$_itemName (${_itemSku ?? ''})';

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? l10n.bom_edit : l10n.bom_new)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(BkdSpacing.md),
                children: <Widget>[
                  BkdCard(
                    child: Column(
                      children: <Widget>[
                        ListTile(
                          key: const Key('bom_finished_item'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.bom_finishedItem),
                          subtitle: Text(itemLabel),
                          onTap: _isEdit || !canEdit ? null : _pickFinishedItem,
                          trailing: IconButton(
                            key: const Key('bom_pick_item'),
                            tooltip: l10n.production_pickItem,
                            icon: const Icon(Icons.search),
                            onPressed: _isEdit || !canEdit ? null : _pickFinishedItem,
                          ),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('bom_name'),
                          controller: _name,
                          label: l10n.bom_name,
                          enabled: canEdit,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(120),
                          ],
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('bom_notes'),
                          controller: _notes,
                          label: l10n.bom_notes,
                          enabled: canEdit,
                          maxLines: 3,
                          minLines: 2,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(4000),
                          ],
                        ),
                      ],
                    ),
                  ),
                  BkdSectionHeader(title: l10n.bom_components),
                  for (final line in _lines)
                    _LineTile(
                      line: line,
                      enabled: canEdit,
                      onRemove: canEdit ? () => _remove(line) : null,
                    ),
                  const SizedBox(height: BkdSpacing.xs),
                  BkdButton(
                    key: const Key('bom_add_line'),
                    label: l10n.bom_addComponent,
                    icon: Icons.add,
                    variant: BkdButtonVariant.secondary,
                    onPressed: canEdit ? _addLine : null,
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('bom_save'),
                    label: l10n.bom_save,
                    icon: Icons.check,
                    expand: true,
                    onSubmit: canEdit ? _save : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickFinishedItem() async {
    final Item? item = await showItemPicker(context);
    if (item == null || !mounted) return;
    setState(() {
      _itemId = item.itemId;
      _itemName = item.label;
      _itemSku = item.sku;
    });
  }

  Future<void> _addLine() async {
    final l10n = AppLocalizations.of(context);
    if (_lines.length >= 500) {
      BkdSnackBars.error(context, l10n.bom_needComponents);
      return;
    }
    final Item? item = await showItemPicker(context);
    if (item == null || !mounted) return;
    if (_lines.any((line) => line.itemId == item.itemId)) {
      BkdSnackBars.error(context, l10n.bom_duplicate);
      return;
    }
    setState(() {
      _lines.add(
        _LineDraft(
          itemId: item.itemId,
          itemName: item.label,
          itemSku: item.sku,
          unitCode: item.unitCode,
        ),
      );
    });
  }

  void _remove(_LineDraft line) {
    setState(() => _lines.remove(line));
    line.dispose();
  }

  BomWrite _write() => BomWrite(
    itemId: _isEdit ? null : _itemId,
    name: _optional(_name),
    notes: _optional(_notes),
    lines: <BomLineInput>[
      for (final line in _lines)
        BomLineInput(
          materialItemId: line.itemId,
          quantityPerUnit: line.quantity.text.trim(),
          wastePercent: _normalizedWaste(line.waste.text),
        ),
    ],
  );

  /// A numeric zero is the same as no expected waste; omit it rather than
  /// sending `0.00`, so the update clears/keeps the contract's default.
  static String? _normalizedWaste(String raw) {
    final String value = raw.trim();
    if (value.isEmpty || _isZero(value)) return null;
    return value;
  }

  static String? _optional(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    if (_isEdit && !widget.bom!.isDraft) throw const _InvalidForm();
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    if (!_isEdit && _itemId == null) {
      BkdSnackBars.error(context, l10n.bom_needItem);
      throw const _InvalidForm();
    }
    if (_lines.isEmpty || _lines.length > 500) {
      BkdSnackBars.error(context, l10n.bom_needComponents);
      throw const _InvalidForm();
    }
    for (final line in _lines) {
      if (!_validQuantity(line.quantity.text.trim()) || !_validWaste(line.waste.text.trim())) {
        BkdSnackBars.error(context, l10n.bom_needComponents);
        throw const _InvalidForm();
      }
    }

    final BomWrites writes = ref.read(bomWritesProvider);
    try {
      final Bom saved = _isEdit
          ? await writes.update(widget.bom!.bomId, _write(), idempotencyKey: idempotencyKey)
          : await writes.create(_write(), idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, _isEdit ? l10n.bom_updated : l10n.bom_created);
      if (_isEdit) {
        context.pop();
      } else {
        context.pushReplacement(AppRoutes.bom(saved.bomId));
      }
    } on Object catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        failure is AppFailure
            ? ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false)
            : l10n.error_unexpected,
      );
      rethrow;
    }
  }
}

bool _validQuantity(String value) =>
    BomLineInput.quantityPattern.hasMatch(value) &&
    (Decimal.tryParse(value) ?? Decimal.zero) > Decimal.zero;

bool _validWaste(String value) {
  if (value.isEmpty) return true;
  if (!BomLineInput.wastePattern.hasMatch(value)) return false;
  return (Decimal.tryParse(value) ?? Decimal.fromInt(100)) < Decimal.fromInt(100);
}

bool _isZero(String value) => Decimal.tryParse(value) == Decimal.zero;

/// One component row: the item, its quantity per unit and its waste.
final class _LineTile extends StatelessWidget {
  const _LineTile({required this.line, required this.enabled, required this.onRemove});

  final _LineDraft line;
  final bool enabled;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.sm),
      child: BkdCard(
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${line.itemName} (${line.itemSku})',
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  key: Key('bom_remove_${line.itemId}'),
                  tooltip: l10n.bom_removeComponent,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onRemove,
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: BkdTextField(
                    key: Key('bom_qty_${line.itemId}'),
                    controller: line.quantity,
                    label: '${l10n.bom_quantityPerUnit} (${line.unitCode})',
                    enabled: enabled,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(19),
                    ],
                  ),
                ),
                const SizedBox(width: BkdSpacing.sm),
                Expanded(
                  child: BkdTextField(
                    key: Key('bom_waste_${line.itemId}'),
                    controller: line.waste,
                    label: l10n.bom_wastePercent,
                    enabled: enabled,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      LengthLimitingTextInputFormatter(6),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
