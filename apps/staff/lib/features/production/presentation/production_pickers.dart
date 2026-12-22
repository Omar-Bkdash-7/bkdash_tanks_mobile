import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/boms_controller.dart';
import '../application/equipment_controller.dart';
import '../domain/bom.dart';
import '../domain/equipment.dart';
import 'production_labels.dart';

/// Opens the equipment picker the plan and fuel forms share.
Future<Equipment?> showEquipmentPicker(BuildContext context, {String? selectedId}) {
  return showModalBottomSheet<Equipment>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _EquipmentPicker(selectedId: selectedId),
  );
}

final class _EquipmentPicker extends ConsumerStatefulWidget {
  const _EquipmentPicker({this.selectedId});

  final String? selectedId;

  @override
  ConsumerState<_EquipmentPicker> createState() => _EquipmentPickerState();
}

class _EquipmentPickerState extends ConsumerState<_EquipmentPicker> {
  final TextEditingController _search = TextEditingController();
  List<Equipment> _rows = const <Equipment>[];
  bool _loading = true;
  bool _failed = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final int generation = ++_generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final List<Equipment> equipment = await ref.read(equipmentSearchProvider)(
        _search.text.trim(),
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _rows = equipment;
        _loading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _rows = const <Equipment>[];
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SizedBox(
        height: 440,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(BkdSpacing.md),
              child: BkdTextField(
                key: const Key('production_equipment_search'),
                controller: _search,
                label: l10n.production_equipment,
                onChanged: (_) => _load(),
              ),
            ),
            if (_loading) LinearProgressIndicator(semanticsLabel: l10n.common_loading),
            Expanded(
              child: _failed
                  ? Padding(
                      padding: const EdgeInsets.all(BkdSpacing.lg),
                      child: Text(l10n.error_unexpected),
                    )
                  : _rows.isEmpty && !_loading
                  ? Padding(
                      padding: const EdgeInsets.all(BkdSpacing.lg),
                      child: Text(l10n.equipment_empty),
                    )
                  : ListView(
                      children: <Widget>[
                        for (final equipment in _rows)
                          BkdListTile(
                            key: Key('production_equipment_${equipment.equipmentId}'),
                            title: equipment.name,
                            subtitle:
                                '${equipment.code} · '
                                '${equipmentStatusLabel(l10n, equipment.status)}',
                            trailing: equipment.equipmentId == widget.selectedId
                                ? const Icon(Icons.check)
                                : null,
                            onTap: () => Navigator.of(context).pop(equipment),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the active-recipe picker the plan form uses.
Future<Bom?> showActiveBomPicker(BuildContext context) {
  return showModalBottomSheet<Bom>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _BomPicker(),
  );
}

final class _BomPicker extends ConsumerStatefulWidget {
  const _BomPicker();

  @override
  ConsumerState<_BomPicker> createState() => _BomPickerState();
}

class _BomPickerState extends ConsumerState<_BomPicker> {
  List<Bom> _rows = const <Bom>[];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    try {
      final List<Bom> boms = await ref.read(activeBomSearchProvider)();
      if (!mounted) return;
      setState(() {
        _rows = boms;
        _loading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SizedBox(
        height: 440,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(BkdSpacing.md),
              child: Text(l10n.run_selectBom, style: Theme.of(context).textTheme.titleMedium),
            ),
            if (_loading) LinearProgressIndicator(semanticsLabel: l10n.common_loading),
            Expanded(
              child: _failed
                  ? Padding(
                      padding: const EdgeInsets.all(BkdSpacing.lg),
                      child: Text(l10n.error_unexpected),
                    )
                  : _rows.isEmpty && !_loading
                  ? Padding(
                      padding: const EdgeInsets.all(BkdSpacing.lg),
                      child: Text(l10n.run_noBoms),
                    )
                  : ListView(
                      children: <Widget>[
                        for (final bom in _rows)
                          BkdListTile(
                            key: Key('production_bom_${bom.bomId}'),
                            title: bom.name ?? bom.itemName,
                            subtitle: '${bom.itemSku} · ${l10n.bom_version} ${bom.version}',
                            onTap: () => Navigator.of(context).pop(bom),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
