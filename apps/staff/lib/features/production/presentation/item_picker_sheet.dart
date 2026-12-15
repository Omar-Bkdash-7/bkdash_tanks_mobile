import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../inventory/application/inventory_providers.dart';
import '../../inventory/domain/item.dart';

/// Opens the inventory item picker the production forms share.
///
/// One sheet serves the BOM's finished item and components, the equipment's
/// default fuel item and a fuel record's item, so the search, the generation
/// guard and the empty state exist once.
Future<Item?> showItemPicker(BuildContext context, {String? searchHint}) {
  return showModalBottomSheet<Item>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _ItemPicker(searchHint: searchHint),
  );
}

final class _ItemPicker extends ConsumerStatefulWidget {
  const _ItemPicker({this.searchHint});

  final String? searchHint;

  @override
  ConsumerState<_ItemPicker> createState() => _ItemPickerState();
}

class _ItemPickerState extends ConsumerState<_ItemPicker> {
  final TextEditingController _search = TextEditingController();
  List<Item> _rows = const <Item>[];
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
    if (!mounted) return;
    final int generation = ++_generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final ItemPage page = await ref
          .read(itemsRepositoryProvider)
          .list(search: _search.text.trim(), limit: 20);
      if (!mounted || generation != _generation) return;
      setState(() {
        _rows = page.items;
        _loading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _rows = const <Item>[];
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
                  key: const Key('production_item_search'),
                  controller: _search,
                  label: widget.searchHint ?? l10n.production_pickItem,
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
                        child: Text(l10n.production_noItems),
                      )
                    : ListView(
                        children: <Widget>[
                          for (final item in _rows)
                            BkdListTile(
                              key: Key('production_item_${item.itemId}'),
                              title: item.label,
                              subtitle: '${item.sku} · ${item.unitCode}',
                              onTap: () => Navigator.of(context).pop(item),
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
