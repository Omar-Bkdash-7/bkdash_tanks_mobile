import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/suppliers_controller.dart';
import '../domain/supplier.dart';

/// Opens the active-supplier picker shared by the purchase forms.
Future<Supplier?> showSupplierPicker(BuildContext context) {
  return showModalBottomSheet<Supplier>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _SupplierPicker(),
  );
}

/// One search field over the supplier list.
final class _SupplierPicker extends ConsumerStatefulWidget {
  const _SupplierPicker();

  @override
  ConsumerState<_SupplierPicker> createState() => _SupplierPickerState();
}

class _SupplierPickerState extends ConsumerState<_SupplierPicker> {
  final TextEditingController _search = TextEditingController();
  List<Supplier> _rows = const <Supplier>[];
  bool _loading = true;
  bool _failed = false;

  /// A later search replaces an earlier one; an answer that is no longer the
  /// current search cannot repaint the list.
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
    final int generation = ++_generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final SupplierPage page = await ref
          .read(suppliersRepositoryProvider)
          .list(search: _search.text.trim(), limit: 20);
      if (!mounted || generation != _generation) return;
      setState(() {
        _rows = page.suppliers.where((supplier) => supplier.isActive).toList(growable: false);
        _loading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _rows = const <Supplier>[];
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SizedBox(
          height: 420,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(BkdSpacing.md),
                child: BkdTextField(
                  key: const Key('procurement_supplier_search'),
                  controller: _search,
                  label: l10n.suppliers_searchHint,
                  onChanged: (_) => _load(),
                ),
              ),
              if (_loading) const LinearProgressIndicator(),
              Expanded(
                child: _failed
                    ? Padding(
                        padding: const EdgeInsets.all(BkdSpacing.lg),
                        child: Text(l10n.error_unexpected),
                      )
                    : _rows.isEmpty && !_loading
                    ? Padding(
                        padding: const EdgeInsets.all(BkdSpacing.lg),
                        child: Text(l10n.suppliers_empty),
                      )
                    : ListView(
                        children: <Widget>[
                          for (final supplier in _rows)
                            BkdListTile(
                              key: Key('procurement_supplier_${supplier.supplierId}'),
                              title: supplier.name,
                              subtitle: supplier.code,
                              onTap: () => Navigator.of(context).pop(supplier),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
