import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../inventory/domain/item.dart';
import '../../permissions/application/permissions_controller.dart';
import '../application/equipment_controller.dart';
import '../domain/equipment.dart';
import 'item_picker_sheet.dart';
import 'production_labels.dart';

/// The create and edit form of S6.1.
///
/// The validators are the contract's own shapes, so the form stops a request
/// the server already names invalid. A create leaves the status to the server
/// (it starts `ACTIVE`); an edit sends it, because the contract's update route
/// lets a supervisor retire equipment.
class EquipmentFormScreen extends ConsumerWidget {
  const EquipmentFormScreen({super.key, this.equipmentId});

  /// Null on the create route, the equipment to edit otherwise.
  final String? equipmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final String? id = equipmentId;
    if (id == null) return const _Form(equipment: null);

    final AsyncValue<Equipment> equipment = ref.watch(equipmentProvider(id));
    return switch (equipment) {
      AsyncData<Equipment>(:final value) => _Form(equipment: value),
      AsyncError<Equipment>(:final error) => Scaffold(
        appBar: AppBar(title: Text(l10n.equipment_edit)),
        body: Padding(
          padding: const EdgeInsets.all(BkdSpacing.lg),
          child: BkdAsyncView<Equipment>(
            state: error is ForbiddenFailure
                ? const BkdAsyncForbidden<Equipment>()
                : BkdAsyncFailure<Equipment>(
                    error is AppFailure ? error : const UnknownFailure(),
                    onRetry: () => ref.invalidate(equipmentProvider(id)),
                  ),
            builder: (context, value) => const SizedBox.shrink(),
          ),
        ),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(l10n.equipment_edit)),
        body: const BkdSkeletonList(itemCount: 6),
      ),
    };
  }
}

/// A form that failed its own validators; the button must not look completed.
final class _InvalidForm implements Exception {
  const _InvalidForm();
}

final class _Form extends ConsumerStatefulWidget {
  const _Form({required this.equipment});

  final Equipment? equipment;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _code = TextEditingController(text: widget.equipment?.code);
  late final TextEditingController _name = TextEditingController(text: widget.equipment?.name);
  late final TextEditingController _notes = TextEditingController(text: widget.equipment?.notes);

  late EquipmentType _type = widget.equipment?.type ?? EquipmentType.machine;
  late EquipmentStatus _status = widget.equipment?.status ?? EquipmentStatus.active;
  late String? _fuelItemId = widget.equipment?.defaultFuelItemId;
  String? _fuelItemName;

  bool get _isEdit => widget.equipment != null;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool canWrite = ref.watch(permissionsProvider)?.can(Permission.productionWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? l10n.equipment_edit : l10n.equipment_new)),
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
                        BkdTextField(
                          key: const Key('equipment_code'),
                          controller: _code,
                          label: l10n.equipment_code,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(20),
                          ],
                          validator: (value) => _validateCode(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('equipment_name'),
                          controller: _name,
                          label: l10n.equipment_name,
                          textCapitalization: TextCapitalization.words,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(120),
                          ],
                          validator: (value) => _required(l10n, value),
                        ),
                        const SizedBox(height: BkdSpacing.sm),
                        DropdownButtonFormField<EquipmentType>(
                          key: const Key('equipment_type'),
                          initialValue: _type,
                          decoration: InputDecoration(labelText: l10n.equipment_type),
                          items: <DropdownMenuItem<EquipmentType>>[
                            for (final type in EquipmentType.values)
                              DropdownMenuItem<EquipmentType>(
                                value: type,
                                child: Text(equipmentTypeLabel(l10n, type)),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) setState(() => _type = value);
                          },
                        ),
                        if (_isEdit) ...<Widget>[
                          const SizedBox(height: BkdSpacing.sm),
                          DropdownButtonFormField<EquipmentStatus>(
                            key: const Key('equipment_status'),
                            initialValue: _status,
                            decoration: InputDecoration(labelText: l10n.equipment_status),
                            items: <DropdownMenuItem<EquipmentStatus>>[
                              for (final status in EquipmentStatus.values)
                                DropdownMenuItem<EquipmentStatus>(
                                  value: status,
                                  child: Text(equipmentStatusLabel(l10n, status)),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) setState(() => _status = value);
                            },
                          ),
                        ],
                        const SizedBox(height: BkdSpacing.sm),
                        ListTile(
                          key: const Key('equipment_fuel_item'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.equipment_defaultFuel),
                          subtitle: Text(
                            _fuelItemName ??
                                (_fuelItemId == null
                                    ? l10n.equipment_noFuel
                                    : l10n.equipment_fuelSet),
                          ),
                          onTap: _pickFuelItem,
                          trailing: IconButton(
                            key: const Key('equipment_pick_fuel'),
                            tooltip: l10n.production_pickItem,
                            icon: const Icon(Icons.search),
                            onPressed: _pickFuelItem,
                          ),
                        ),
                        if (_fuelItemId != null)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              key: const Key('equipment_clear_fuel'),
                              onPressed: () => setState(() {
                                _fuelItemId = null;
                                _fuelItemName = null;
                              }),
                              icon: const Icon(Icons.close),
                              label: Text(l10n.equipment_clearFuel),
                            ),
                          ),
                        const SizedBox(height: BkdSpacing.sm),
                        BkdTextField(
                          key: const Key('equipment_notes'),
                          controller: _notes,
                          label: l10n.equipment_notes,
                          maxLines: 3,
                          minLines: 2,
                          inputFormatters: <TextInputFormatter>[
                            LengthLimitingTextInputFormatter(4000),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: BkdSpacing.lg),
                  BkdIdempotentButton(
                    key: const Key('equipment_save'),
                    label: l10n.equipment_save,
                    icon: Icons.check,
                    expand: true,
                    onSubmit: canWrite ? _save : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickFuelItem() async {
    final Item? item = await showItemPicker(context);
    if (item == null || !mounted) return;
    setState(() {
      _fuelItemId = item.itemId;
      _fuelItemName = item.label;
    });
  }

  EquipmentWrite _write() => EquipmentWrite(
    code: _code.text.trim(),
    name: _name.text.trim(),
    type: _type,
    status: _isEdit ? _status : null,
    defaultFuelItemId: _fuelItemId,
    notes: _optional(_notes),
  );

  static String? _optional(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save(String idempotencyKey) async {
    if (!(_formKey.currentState?.validate() ?? false)) throw const _InvalidForm();
    final l10n = AppLocalizations.of(context);
    final EquipmentWrites writes = ref.read(equipmentWritesProvider);
    try {
      final Equipment saved = _isEdit
          ? await writes.update(
              widget.equipment!.equipmentId,
              _write(),
              idempotencyKey: idempotencyKey,
            )
          : await writes.create(_write(), idempotencyKey: idempotencyKey);
      if (!mounted) return;
      BkdSnackBars.success(context, _isEdit ? l10n.equipment_updated : l10n.equipment_created);
      if (_isEdit) {
        context.pop();
      } else {
        context.pushReplacement(AppRoutes.equipment(saved.equipmentId));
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

  String? _required(AppLocalizations l10n, String? value) {
    final String name = value?.trim() ?? '';
    if (name.isEmpty || name.length > 120) return l10n.equipment_needName;
    return null;
  }

  String? _validateCode(AppLocalizations l10n, String? value) {
    final String code = value?.trim() ?? '';
    if (code.isEmpty) return l10n.equipment_needCode;
    return EquipmentWrite.codePattern.hasMatch(code) ? null : l10n.equipment_fieldCode;
  }
}
