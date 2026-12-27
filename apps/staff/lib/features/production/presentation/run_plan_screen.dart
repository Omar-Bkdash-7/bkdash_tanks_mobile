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
import '../../permissions/application/permissions_controller.dart';
import '../../sales/application/sales_config.dart';
import '../application/runs_controller.dart';
import '../domain/bom.dart';
import '../domain/equipment.dart';
import '../domain/production_run.dart';
import 'production_pickers.dart';

/// The plan step of S6.3: the recipe, the planned quantity, the equipment, the
/// shift and the date.
///
/// The contract requires at least one output and a BOM per output, so the form
/// takes one recipe and one quantity; a second output is a second run, which
/// keeps the completion sheet honest about what it counts.
class RunPlanScreen extends ConsumerStatefulWidget {
  const RunPlanScreen({super.key});

  @override
  ConsumerState<RunPlanScreen> createState() => _RunPlanScreenState();
}

class _RunPlanScreenState extends ConsumerState<RunPlanScreen> {
  final TextEditingController _quantity = TextEditingController();
  final TextEditingController _shift = TextEditingController();
  final TextEditingController _note = TextEditingController();

  Equipment? _equipment;
  Bom? _bom;
  late BusinessDate _plannedDate = currentBusinessDate(ref.read(clockProvider).now());

  @override
  void dispose() {
    _quantity.dispose();
    _shift.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool canWrite = ref.watch(permissionsProvider)?.can(Permission.productionWrite) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.run_new)),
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
                        key: const Key('run_bom_pick'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.run_bom),
                        subtitle: Text(
                          _bom == null
                              ? l10n.run_pickBom
                              : '${_bom!.name ?? _bom!.itemName} · ${_bom!.itemSku}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _pickBom,
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      BkdTextField(
                        key: const Key('run_goodQty'),
                        controller: _quantity,
                        label: l10n.run_goodQty,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      ListTile(
                        key: const Key('run_equipment_pick'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.run_equipment),
                        subtitle: Text(_equipment?.name ?? l10n.run_pickEquipment),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _pickEquipment,
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      BkdTextField(
                        key: const Key('run_shift'),
                        controller: _shift,
                        label: l10n.run_shift,
                        inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(20)],
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      ListTile(
                        key: const Key('run_plannedDate'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.run_plannedDate),
                        subtitle: Text(_plannedDate.iso8601),
                        trailing: const Icon(Icons.calendar_today_outlined),
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: BkdSpacing.sm),
                      BkdTextField(
                        key: const Key('run_note'),
                        controller: _note,
                        label: l10n.run_note,
                        maxLines: 3,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(4000),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: BkdSpacing.lg),
                if (canWrite)
                  BkdIdempotentButton(
                    key: const Key('run_save'),
                    label: l10n.run_planSave,
                    icon: Icons.playlist_add_check_outlined,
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

  Future<void> _pickBom() async {
    final Bom? bom = await showActiveBomPicker(context);
    if (bom == null || !mounted) return;
    setState(() => _bom = bom);
  }

  Future<void> _pickEquipment() async {
    final Equipment? equipment = await showEquipmentPicker(context);
    if (equipment == null || !mounted) return;
    setState(() => _equipment = equipment);
  }

  /// The same path the other forms use: the calendar starts on the local day
  /// (not its UTC midnight, which reads as the previous day west of UTC) and
  /// the picked day becomes the business date from its own fields.
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_plannedDate.year, _plannedDate.month, _plannedDate.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _plannedDate = currentBusinessDate(picked));
  }

  Future<void> _save(String idempotencyKey) async {
    final l10n = AppLocalizations.of(context);
    final String quantity = _quantity.text.trim();
    if (_bom == null || !_validQuantity(quantity)) {
      BkdSnackBars.error(context, l10n.run_needOutput);
      throw const _InvalidPlan();
    }

    try {
      final ProductionRun run = await ref
          .read(runWritesProvider)
          .plan(
            RunPlan(
              equipmentId: _equipment?.equipmentId,
              shift: _shift.text.trim().isEmpty ? null : _shift.text.trim(),
              plannedDate: _plannedDate,
              note: _note.text.trim().isEmpty ? null : _note.text.trim(),
              outputs: <RunOutputInput>[RunOutputInput(bomId: _bom!.bomId, goodQty: quantity)],
            ),
            idempotencyKey: idempotencyKey,
          );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.run_planned);
      context.go(AppRoutes.run(run.runId));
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

  /// The contract's quantity shape, and something above zero.
  static bool _validQuantity(String value) {
    if (!RunOutputInput.quantityPattern.hasMatch(value)) return false;
    return (Decimal.tryParse(value) ?? Decimal.zero) > Decimal.zero;
  }
}

final class _InvalidPlan implements Exception {
  const _InvalidPlan();
}
