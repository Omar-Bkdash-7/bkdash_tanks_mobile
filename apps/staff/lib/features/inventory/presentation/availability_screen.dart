import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:bkdash_l10n/bkdash_l10n.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../permissions/application/permissions_controller.dart';
import '../application/availability_controller.dart';
import '../application/items_controller.dart';
import '../domain/item.dart';
import '../domain/stock.dart';
import 'quantity_text.dart';

/// The quick availability check of S4.3.
///
/// One field takes a scan or a search term; a single match is added at once and
/// a list of matches is offered when the term is ambiguous. The check sends
/// every line in one request, and the answer says what the shelf holds right
/// now — it never reserves anything.
class AvailabilityScreen extends ConsumerStatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  ConsumerState<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

/// A quantity field and its focus, so a scan can refresh the text only when the
/// clerk is not typing.
final class _QuantityField {
  _QuantityField(String text) : controller = TextEditingController(text: text);

  final TextEditingController controller;
  final FocusNode focus = FocusNode();

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

class _AvailabilityScreenState extends ConsumerState<AvailabilityScreen> {
  final TextEditingController _scan = TextEditingController();

  /// One quantity field per line, kept across rebuilds so the text, the cursor
  /// and the keyboard stay where the clerk left them.
  final Map<String, _QuantityField> _quantities = <String, _QuantityField>{};
  List<Item> _matches = const <Item>[];
  bool _searching = false;
  String? _searchMessage;

  @override
  void dispose() {
    _scan.dispose();
    for (final field in _quantities.values) {
      field.dispose();
    }
    super.dispose();
  }

  _QuantityField _quantityOf(AvailabilityDraftLine line) {
    final _QuantityField field = _quantities.putIfAbsent(
      line.item.itemId,
      () => _QuantityField(formatQuantity(line.quantity)),
    );
    // A scan that raises an existing line updates the field, unless the clerk is
    // typing in it right now.
    final Quantity? shown = _parse(field.controller.text);
    if ((shown == null || shown != line.quantity) && !field.focus.hasFocus) {
      field.controller.text = formatQuantity(line.quantity);
    }
    return field;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final AvailabilityState state = ref.watch(availabilityControllerProvider);
    final AvailabilityController controller = ref.read(availabilityControllerProvider.notifier);
    final bool canRead = ref.watch(permissionsProvider)?.can(Permission.inventoryRead) ?? false;

    if (!canRead) return const Scaffold(body: BkdForbiddenState());

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inventory_availabilityTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(BkdSpacing.md),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: BkdTextField(
                        key: const Key('availability_scan'),
                        controller: _scan,
                        label: l10n.inventory_scanHint,
                        prefixIcon: const Icon(Icons.qr_code_scanner),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _resolve(),
                      ),
                    ),
                    const SizedBox(width: BkdSpacing.xs),
                    BkdButton(
                      label: l10n.common_actionAdd,
                      onPressed: _searching ? null : _resolve,
                    ),
                  ],
                ),
                if (_searching)
                  LinearProgressIndicator(minHeight: 2, semanticsLabel: l10n.common_loading),
                if (_searchMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: BkdSpacing.xs),
                    child: Text(
                      _searchMessage!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                for (final item in _matches)
                  Padding(
                    padding: const EdgeInsets.only(top: BkdSpacing.xxs),
                    child: BkdCard(
                      padding: EdgeInsets.zero,
                      child: BkdListTile(
                        key: Key('availability_match_${item.itemId}'),
                        title: item.name,
                        subtitle: '${item.sku} · ${item.unitCode}',
                        leading: const Icon(Icons.add_circle_outline),
                        onTap: () => _add(item),
                      ),
                    ),
                  ),
                const SizedBox(height: BkdSpacing.md),
                BkdSectionHeader(title: l10n.inventory_availabilityLines),
                if (state.lines.isEmpty)
                  BkdEmptyState(
                    title: l10n.inventory_availabilityEmpty,
                    message: l10n.inventory_availabilityEmptyBody,
                    icon: Icons.fact_check_outlined,
                  )
                else
                  for (final line in state.lines) _line(l10n, controller, line),
                if (state.lines.isNotEmpty) ...<Widget>[
                  const SizedBox(height: BkdSpacing.md),
                  BkdButton(
                    key: const Key('availability_check'),
                    label: l10n.inventory_availabilityCheck,
                    icon: Icons.search,
                    expand: true,
                    loading: state.checking,
                    onPressed: state.canCheck ? controller.check : null,
                  ),
                ],
                if (state.failure != null)
                  Padding(
                    padding: const EdgeInsets.only(top: BkdSpacing.sm),
                    child: Text(
                      state.failure!.message ?? l10n.error_unexpected,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                if (state.result != null) _result(l10n, state),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(
    AppLocalizations l10n,
    AvailabilityController controller,
    AvailabilityDraftLine line,
  ) {
    final _QuantityField field = _quantityOf(line);
    return Padding(
      padding: const EdgeInsets.only(bottom: BkdSpacing.xs),
      child: BkdCard(
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(line.item.name, style: Theme.of(context).textTheme.titleSmall),
                  Text(
                    '${line.item.sku} · ${line.item.unitCode}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 110,
              child: BkdNumericField(
                key: Key('availability_qty_${line.item.itemId}'),
                controller: field.controller,
                focusNode: field.focus,
                label: l10n.inventory_quantity,
                kind: BkdNumericKind.quantity,
                onChanged: (text) {
                  final Quantity? quantity = _parse(text);
                  if (quantity != null) controller.setQuantity(line.item.itemId, quantity);
                },
              ),
            ),
            IconButton(
              key: Key('availability_remove_${line.item.itemId}'),
              tooltip: l10n.common_actionRemove,
              icon: const Icon(Icons.close),
              onPressed: () => controller.remove(line.item.itemId),
            ),
          ],
        ),
      ),
    );
  }

  Widget _result(AppLocalizations l10n, AvailabilityState state) {
    final AvailabilityResult result = state.result!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: BkdSpacing.md),
        BkdSectionHeader(title: l10n.inventory_availabilityResult),
        BkdCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              BkdStatusChip(
                label: result.allSufficient
                    ? l10n.inventory_availabilitySufficient
                    : l10n.inventory_availabilityShort,
                tone: result.allSufficient ? BkdTone.success : BkdTone.danger,
              ),
              const SizedBox(height: BkdSpacing.xs),
              for (final line in result.lines)
                Padding(
                  padding: const EdgeInsets.only(top: BkdSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        state.itemFor(line.itemId)?.name ?? line.sku,
                        style: theme.textTheme.titleSmall,
                      ),
                      BkdKeyValueRow(
                        label: l10n.inventory_requested,
                        value: formatQuantity(line.requested),
                      ),
                      BkdKeyValueRow(
                        label: l10n.inventory_available,
                        value: formatQuantity(line.available),
                      ),
                      if (!line.sufficient)
                        BkdKeyValueRow(
                          label: l10n.inventory_shortage,
                          value: formatQuantity(line.shortage),
                          valueStyle: TextStyle(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _resolve() async {
    final l10n = AppLocalizations.of(context);
    final String term = _scan.text.trim();
    if (term.isEmpty) return;
    setState(() {
      _searching = true;
      _searchMessage = null;
      _matches = const <Item>[];
    });
    try {
      final List<Item> items = await ref.read(itemSearchProvider)(term, limit: 10);
      if (!mounted) return;
      if (items.isEmpty) {
        setState(() {
          _searching = false;
          _searchMessage = l10n.inventory_scanUnknown(term);
        });
        return;
      }
      if (items.length == 1) {
        setState(() => _searching = false);
        _add(items.single);
        return;
      }
      setState(() {
        _searching = false;
        _matches = items;
      });
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _searchMessage = failure.message ?? l10n.error_unexpected;
      });
    }
  }

  void _add(Item item) {
    ref.read(availabilityControllerProvider.notifier).add(item, Quantity(Decimal.one));
    _scan.clear();
    setState(() => _matches = const <Item>[]);
  }

  Quantity? _parse(String text) {
    final String raw = text.trim();
    if (!RegExp(r'^\d{1,15}(\.\d{1,3})?$').hasMatch(raw)) return null;
    final Quantity quantity = Quantity.parse(raw);
    return quantity.value > Decimal.zero ? quantity : null;
  }
}
