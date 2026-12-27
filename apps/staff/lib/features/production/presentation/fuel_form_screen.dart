import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../inventory/domain/item.dart';
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../application/equipment_controller.dart';
import '../application/fuel_controller.dart';
import '../domain/equipment.dart';
import '../domain/fuel_log.dart';
import 'item_picker_sheet.dart';
import 'production_pickers.dart';

/// Records one fuel use (S6.4): the equipment, the fuel item, the quantity and
/// the day. The stock posting is the server's; the form only sends the record.
class FuelFormScreen extends ConsumerStatefulWidget {
  const FuelFormScreen({super.key, this.equipmentId});

  /// Set when the form opens from one piece of equipment.
  final String? equipmentId;

  @override
  ConsumerState<FuelFormScreen> createState() => _FuelFormScreenState();
}

class _FuelFormScreenState extends ConsumerState<FuelFormScreen> {
  final TextEditingController _quantity = TextEditingController();
  final TextEditingController _hours = TextEditingController();
  final TextEditingController _note = TextEditingController();

  Equipment? _equipment;
  Item? _fuelItem;
  late BusinessDate _date = currentBusinessDate(ref.read(clockProvider).now());

  @override
  void initState() {
    super.initState();
    final String? id = widget.equipmentId;
    if (id != null) {
      Future<void>.microtask(() async {
        try {
          final Equipment equipment = await ref.read(equipmentProvider(id).future);
          if (mounted) setState(() => _equipment = equipment);
        } on Object {
          // The picker still works; a name is not worth blocking the form.
        }
      });
    }
  }

  @override
  void dispose() {
    _quantity.dispose();
    _hours.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool canWrite = ref.watch(permissionsProvider)?.can(Permission.productionWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.fuel_new)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                BkdCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ListTile(
                        key: const Key('fuel_equipment_pick'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.fuel_equipment),
                        subtitle: Text(
                          _equipment == null
                              ? l10n.run_pickEquipment
                              : '${_equipment!.name} · ${_equipment!.code}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _pickEquipment,
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      ListTile(
                        key: const Key('fuel_item_pick'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.fuel_item),
                        subtitle: Text(
                          _fuelItem == null
                              ? l10n.production_pickItem
                              : '${_fuelItem!.label} · ${_fuelItem!.sku}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _pickItem,
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      BkdTextField(
                        key: const Key('fuel_quantity'),
                        controller: _quantity,
                        label: '${l10n.fuel_quantity} (${_fuelItem?.unitCode ?? ''})',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      ListTile(
                        key: const Key('fuel_date'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.fuel_date),
                        subtitle: Text(_date.iso8601),
                        trailing: const Icon(Icons.calendar_today_outlined),
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      BkdTextField(
                        key: const Key('fuel_hours'),
                        controller: _hours,
                        label: l10n.fuel_hours,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      BkdTextField(
                        key: const Key('fuel_note'),
                        controller: _note,
                        label: l10n.fuel_note,
                        maxLines: 3,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(FuelWrite.noteMaxLength),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BkdSpacing.lg),
                if (canWrite)
                  BkdIdempotentButton(
                    key: const Key('fuel_save'),
                    label: l10n.fuel_save,
                    icon: Icons.check_outlined,
                    expand: true,
                    onSubmit: _save,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickEquipment() async {
    final Equipment? equipment = await showEquipmentPicker(
      context,
      selectedId: _equipment?.equipmentId,
    );
    if (equipment == null || !mounted) return;
    setState(() => _equipment = equipment);
  }

  Future<void> _pickItem() async {
    final Item? item = await showItemPicker(
      context,
      searchHint: AppLocalizations.of(context).fuel_item,
    );
    if (item == null || !mounted) return;
    setState(() => _fuelItem = item);
  }

  /// The same path the run plan uses: the calendar starts on the local day
  /// (not its UTC midnight, which reads as the previous day west of UTC) and
  /// the picked day becomes the business date from its own fields.
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_date.year, _date.month, _date.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = currentBusinessDate(picked));
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    final String quantity = _quantity.text.trim();
    if (_equipment == null || _fuelItem == null) {
      BkdSnackBars.error(context, l10n.fuel_needEquipment);
      throw const _InvalidFuel();
    }
    if (!_isQuantity(quantity)) {
      BkdSnackBars.error(context, l10n.fuel_needQuantity);
      throw const _InvalidFuel();
    }
    final String hours = _hours.text.trim();
    if (hours.isNotEmpty && !FuelWrite.hoursPattern.hasMatch(hours)) {
      BkdSnackBars.error(context, l10n.fuel_needQuantity);
      throw const _InvalidFuel();
    }

    try {
      final FuelLog log = await ref
          .read(fuelWritesProvider)
          .record(
            FuelWrite(
              equipmentId: _equipment!.equipmentId,
              fuelItemId: _fuelItem!.itemId,
              quantity: quantity,
              businessDate: _date,
              hoursRun: hours.isEmpty ? null : hours,
              note: _note.text.trim().isEmpty ? null : _note.text.trim(),
            ),
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.fuel_recorded);
      context.go(AppRoutes.fuelLog(log.usageId));
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(
        context,
        ErrorMessageResolver(l10n).forFailure(failure, includeSupportCode: false),
      );
      rethrow;
    } on Object {
      if (!mounted) return;
      BkdSnackBars.error(context, l10n.error_unexpected);
      rethrow;
    }
  }

  static bool _isQuantity(String value) =>
      FuelWrite.quantityPattern.hasMatch(value) &&
      (Decimal.tryParse(value) ?? Decimal.zero) > Decimal.zero;
}

final class _InvalidFuel implements Exception {
  const _InvalidFuel();
}
