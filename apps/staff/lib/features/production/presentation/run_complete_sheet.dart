import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../inventory/presentation/quantity_text.dart';
import '../domain/production_run.dart';

/// What the supervisor counted: the output and every component.
///
/// [outputs] is null when a counted output has no recipe: the contract's
/// output body requires a `bomId` and rejects null, so the request leaves the
/// outputs out instead of losing them or sending an invalid uuid.
final class RunCounts {
  const RunCounts({required this.outputs, required this.materials});

  final List<RunOutputInput>? outputs;
  final List<RunMaterialInput> materials;
}

/// Opens the completion sheet of S6.3.
///
/// The output and the components start at the planned values (the BOM's
/// quantity sits in the run's material lines when the server filled them), and
/// each component shows its variance as the number changes: waste is the
/// difference the supervisor can see before the tap, not a figure in a report
/// the next day.
Future<RunCounts?> showRunCompleteSheet(BuildContext context, ProductionRun run) {
  return showBkdBottomSheet<RunCounts>(
    context: context,
    builder: (context) => _CompleteSheet(run: run),
  );
}

final class _CompleteSheet extends StatefulWidget {
  const _CompleteSheet({required this.run});

  final ProductionRun run;

  @override
  State<_CompleteSheet> createState() => _CompleteSheetState();
}

class _CompleteSheetState extends State<_CompleteSheet> {
  late final Map<String, TextEditingController> _outputs = <String, TextEditingController>{
    for (final output in widget.run.outputs)
      output.lineId: TextEditingController(text: output.goodQty),
  };
  late final Map<String, TextEditingController> _rejects = <String, TextEditingController>{
    for (final output in widget.run.outputs)
      output.lineId: TextEditingController(text: _isZero(output.rejectQty) ? '' : output.rejectQty),
  };
  late final Map<String, TextEditingController> _materials = <String, TextEditingController>{
    for (final line in widget.run.materials)
      line.lineId: TextEditingController(text: line.actualQty),
  };

  String? _error;

  @override
  void dispose() {
    for (final controller in <TextEditingController>[
      ..._outputs.values,
      ..._rejects.values,
      ..._materials.values,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(BkdSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l10n.run_completeTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: BkdSpacing.xxs),
                  Text(l10n.run_completeBody, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                padding: const EdgeInsets.all(BkdSpacing.md),
                children: <Widget>[
                  BkdSectionHeader(title: l10n.run_outputs),
                  for (final output in widget.run.outputs) ...<Widget>[
                    Text(
                      '${output.itemName} (${output.itemSku})',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: BkdSpacing.sm),
                    BkdTextField(
                      key: Key('run_actual_${output.lineId}'),
                      controller: _outputs[output.lineId],
                      label: '${l10n.run_goodQty} · ${output.unitCode}',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                    ),
                    const SizedBox(height: BkdSpacing.xs),
                    BkdTextField(
                      key: Key('run_reject_${output.lineId}'),
                      controller: _rejects[output.lineId],
                      label: '${l10n.run_rejectQty} · ${output.unitCode}',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                    ),
                    const SizedBox(height: BkdSpacing.sm),
                  ],
                  BkdSectionHeader(title: l10n.run_materials),
                  for (final line in widget.run.materials)
                    Padding(
                      padding: const EdgeInsets.only(bottom: BkdSpacing.sm),
                      child: _MaterialField(
                        line: line,
                        controller: _materials[line.lineId]!,
                        onChanged: () => setState(() {}),
                      ),
                    ),
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: BkdSpacing.sm),
                    Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(BkdSpacing.md),
              child: BkdButton(
                key: const Key('run_confirm_complete'),
                label: l10n.run_complete,
                icon: Icons.check_circle_outline,
                expand: true,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    if (widget.run.outputs.isEmpty || widget.run.materials.isEmpty) {
      setState(() => _error = l10n.run_needActual);
      return;
    }
    // A recipe-less output has no body the contract accepts, so the whole
    // outputs array is omitted; the counted materials still travel.
    final bool describeOutputs = widget.run.outputs.every((output) => output.bomId != null);
    final List<RunOutputInput> outputs = <RunOutputInput>[];
    for (final output in widget.run.outputs) {
      final String good = _outputs[output.lineId]!.text.trim();
      final String reject = _rejects[output.lineId]!.text.trim();
      if (!_valid(good) || (reject.isNotEmpty && !_valid(reject))) {
        setState(() => _error = l10n.run_needActual);
        return;
      }
      if (!_positiveTotal(good, reject)) {
        setState(() => _error = l10n.run_needActual);
        return;
      }
      final String? bomId = output.bomId;
      if (bomId == null) continue;
      outputs.add(
        RunOutputInput(
          bomId: bomId,
          goodQty: good,
          rejectQty: reject.isEmpty || _isZero(reject) ? null : reject,
        ),
      );
    }

    final List<RunMaterialInput> materials = <RunMaterialInput>[];
    for (final line in widget.run.materials) {
      final String actual = _materials[line.lineId]!.text.trim();
      if (!_valid(actual)) {
        setState(() => _error = l10n.run_needActual);
        return;
      }
      materials.add(RunMaterialInput(materialItemId: line.materialItemId, actualQty: actual));
    }

    Navigator.of(context)
        .pop(RunCounts(outputs: describeOutputs ? outputs : null, materials: materials));
  }

  static bool _valid(String value) => RunOutputInput.quantityPattern.hasMatch(value);

  static bool _positiveTotal(String good, String reject) {
    final Decimal total =
        (Decimal.tryParse(good) ?? Decimal.zero) +
        (reject.isEmpty ? Decimal.zero : Decimal.tryParse(reject) ?? Decimal.zero);
    return total > Decimal.zero;
  }
}

bool _isZero(String value) => Decimal.tryParse(value) == Decimal.zero;

/// One component: its planned quantity, the counted field and the variance.
final class _MaterialField extends StatelessWidget {
  const _MaterialField({required this.line, required this.controller, required this.onChanged});

  final RunMaterial line;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String planned = line.plannedQty ?? '';
    final String actual = controller.text.trim();
    final String? variance = _variance(planned, actual);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        BkdTextField(
          key: Key('run_material_${line.lineId}'),
          controller: controller,
          label: '${line.materialName} · ${line.unitCode}',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          onChanged: (_) => onChanged(),
        ),
        if (planned.isNotEmpty || variance != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: BkdSpacing.xxs),
            child: Text(
              <String>[
                if (planned.isNotEmpty) '${l10n.run_planned}: $planned',
                if (variance != null) '${l10n.run_variance}: $variance ${line.unitCode}',
              ].join(' · '),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: variance != null && variance.startsWith('-')
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
            ),
          ),
      ],
    );
  }

  /// Actual minus planned, or null while the field is not a quantity.
  static String? _variance(String planned, String actual) {
    if (planned.isEmpty || !RunOutputInput.quantityPattern.hasMatch(actual)) return null;
    try {
      final Quantity plannedQty = Quantity.parse(planned);
      final Quantity actualQty = Quantity.parse(actual);
      final Quantity variance = Quantity(actualQty.value - plannedQty.value);
      if (variance.value == Decimal.zero) return null;
      return formatQuantity(variance);
    } on Object {
      return null;
    }
  }
}
