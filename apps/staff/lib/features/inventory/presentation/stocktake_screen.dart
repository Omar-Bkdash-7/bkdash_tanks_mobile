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
import '../application/inventory_providers.dart';
import '../application/stocktake_controller.dart';
import '../domain/stock_adjustment.dart';
import 'inventory_labels.dart';
import 'stocktake_views.dart';

/// The counting loop of S4.5: scan, count, see the difference against the
/// system quantity, then save the draft and confirm it.
///
/// The draft is written to the device on every change, so a kill loses nothing;
/// the server draft is written on "Save draft", and a confirmation has to be
/// saved first. Confirming is the irreversible step, so it shows the increases
/// and decreases, then asks for one final confirmation.
class StocktakeScreen extends ConsumerStatefulWidget {
  const StocktakeScreen({super.key});

  @override
  ConsumerState<StocktakeScreen> createState() => _StocktakeScreenState();
}

class _StocktakeScreenState extends ConsumerState<StocktakeScreen> {
  final TextEditingController _scan = TextEditingController();
  final TextEditingController _reason = TextEditingController();

  /// One pair of fields per line, so a rebuild never loses a cursor.
  final Map<String, StocktakeLineFields> _fields = <String, StocktakeLineFields>{};

  bool _busy = false;

  @override
  void dispose() {
    _scan.dispose();
    _reason.dispose();
    for (final fields in _fields.values) {
      fields.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final StocktakeState state = ref.watch(stocktakeControllerProvider);
    final StocktakeController controller = ref.read(stocktakeControllerProvider.notifier);
    final bool canAdjust = ref.watch(permissionsProvider)?.can(Permission.inventoryAdjust) ?? false;

    if (!canAdjust) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.inventory_stocktakeTitle)),
        body: const BkdForbiddenState(),
      );
    }

    // A resumed draft carries its reason; the field shows it without writing it
    // back on every build.
    if (_reason.text.isEmpty && (state.reason ?? '').isNotEmpty) {
      _reason.text = state.reason!;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.inventory_stocktakeTitle),
        actions: <Widget>[
          IconButton(
            key: const Key('stocktake_discard'),
            tooltip: l10n.inventory_stocktakeDiscard,
            icon: const Icon(Icons.delete_outline),
            onPressed: state.lines.isEmpty || _busy ? null : () => _discard(controller),
          ),
          TextButton(
            key: const Key('stocktake_save'),
            onPressed: state.lines.isEmpty || _busy ? null : () => _save(controller),
            child: Text(l10n.inventory_stocktakeSaveDraft),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: state.restoring
                ? const BkdSkeletonList(itemCount: 5)
                : ListView(
                    padding: const EdgeInsets.all(BkdSpacing.md),
                    children: <Widget>[
                      if (state.restored) const StocktakeResumedBanner(),
                      _scanRow(l10n, controller),
                      const SizedBox(height: BkdSpacing.sm),
                      _typeRow(l10n, controller, state),
                      const SizedBox(height: BkdSpacing.xs),
                      _dateChip(l10n, controller, state),
                      const SizedBox(height: BkdSpacing.md),
                      if (state.lines.isEmpty)
                        BkdEmptyState(
                          title: l10n.inventory_stocktakeEmpty,
                          message: l10n.inventory_stocktakeEmptyBody,
                          icon: Icons.qr_code_scanner,
                        )
                      else
                        for (final line in state.lines) _lineCard(controller, line),
                      const SizedBox(height: BkdSpacing.md),
                      _reasonField(controller),
                      if (state.failure != null)
                        Padding(
                          padding: const EdgeInsets.only(top: BkdSpacing.sm),
                          child: Text(
                            ErrorMessageResolver(l10n).forFailure(state.failure!),
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ),
                      if (state.lines.isNotEmpty) ...<Widget>[
                        const SizedBox(height: BkdSpacing.md),
                        StocktakeSummary(state: state),
                        const SizedBox(height: BkdSpacing.md),
                        BkdButton(
                          key: const Key('stocktake_confirm'),
                          label: l10n.inventory_stocktakeConfirm,
                          icon: Icons.check_circle_outline,
                          expand: true,
                          loading: state.confirming,
                          onPressed: _busy ? null : () => _confirm(controller, state),
                        ),
                        const SizedBox(height: BkdSpacing.xs),
                        if (state.adjustmentId != null)
                          BkdButton(
                            key: const Key('stocktake_cancel_draft'),
                            label: l10n.inventory_stocktakeCancelDraft,
                            variant: BkdButtonVariant.secondary,
                            expand: true,
                            onPressed: _busy ? null : () => _cancel(controller),
                          ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _scanRow(AppLocalizations l10n, StocktakeController controller) {
    return Row(
      children: <Widget>[
        Expanded(
          child: BkdTextField(
            key: const Key('stocktake_scan'),
            controller: _scan,
            label: l10n.inventory_scanHint,
            prefixIcon: const Icon(Icons.qr_code_scanner),
            textInputAction: TextInputAction.done,
            onSubmitted: (term) => _scanItem(controller, term),
          ),
        ),
        const SizedBox(width: BkdSpacing.xs),
        BkdButton(
          key: const Key('stocktake_scan_add'),
          label: l10n.common_actionAdd,
          onPressed: _busy ? null : () => _scanItem(controller, _scan.text),
        ),
      ],
    );
  }

  Widget _typeRow(AppLocalizations l10n, StocktakeController controller, StocktakeState state) {
    return Wrap(
      spacing: BkdSpacing.xs,
      children: <Widget>[
        for (final type in AdjustmentType.values)
          ChoiceChip(
            key: Key('stocktake_type_${type.wireName}'),
            label: Text(adjustmentTypeLabel(l10n, type)),
            selected: state.type == type,
            onSelected: (_) => controller.setType(type),
          ),
      ],
    );
  }

  Widget _dateChip(AppLocalizations l10n, StocktakeController controller, StocktakeState state) {
    final BusinessDate date = state.businessDate ?? businessToday(ref.read(clockProvider));
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ActionChip(
        key: const Key('stocktake_date'),
        avatar: const Icon(Icons.event, size: 18),
        label: Text(date.iso8601),
        onPressed: () => _pickDate(controller, date),
      ),
    );
  }

  Widget _lineCard(StocktakeController controller, StocktakeLine line) {
    final fields = _fields.putIfAbsent(line.itemId, () => StocktakeLineFields(line));
    return StocktakeLineCard(
      line: line,
      fields: fields,
      onCounted: (text) {
        controller.setCounted(line.itemId, _parse(text));
        setState(() {});
      },
      onNote: (text) => controller.setNote(line.itemId, text),
      onRemove: () {
        controller.removeLine(line.itemId);
        _fields.remove(line.itemId)?.dispose();
      },
    );
  }

  Widget _reasonField(StocktakeController controller) {
    final l10n = AppLocalizations.of(context);
    return BkdTextField(
      key: const Key('stocktake_reason'),
      controller: _reason,
      label: l10n.inventory_reason,
      hint: l10n.common_reasonHint,
      maxLines: 3,
      minLines: 2,
      inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(2000)],
      onChanged: controller.setReason,
    );
  }

  Future<void> _scanItem(StocktakeController controller, String term) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final ScanResult result = await controller.scan(term);
      if (!mounted) return;
      switch (result) {
        case ScanMatched():
          _scan.clear();
          final StocktakeLine? line = _lineOf(result.item.itemId);
          if (line?.countedQty != null) {
            _fields[result.item.itemId]?.syncCount(line!.countedQty!);
          }
        case ScanUnknown(:final term):
          await _showUnknown(term);
        case ScanUncountable():
          BkdSnackBars.info(context, l10n.inventory_scanNoStock);
      }
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  StocktakeLine? _lineOf(String itemId) {
    for (final line in ref.read(stocktakeControllerProvider).lines) {
      if (line.itemId == itemId) return line;
    }
    return null;
  }

  Future<void> _showUnknown(String term) {
    return showBkdBottomSheet<void>(
      context: context,
      builder: (context) => StocktakeUnknownBarcodeSheet(term: term),
    );
  }

  Future<void> _pickDate(StocktakeController controller, BusinessDate current) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current.asUtcInstant,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    controller.setBusinessDate(BusinessDate.fromDateTime(picked));
  }

  Future<void> _save(StocktakeController controller) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final StockAdjustment saved = await controller.saveDraft(
        idempotencyKey: BkdIdempotentIntent().key,
      );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.inventory_stocktakeSaved(saved.docNo));
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Saves if needed, shows the summary, then asks for the final confirmation.
  Future<void> _confirm(StocktakeController controller, StocktakeState state) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      if (state.adjustmentId == null) {
        await controller.saveDraft(idempotencyKey: BkdIdempotentIntent().key);
      }
      if (!mounted) return;

      final bool? reviewed = await showBkdBottomSheet<bool>(
        context: context,
        builder: (context) => StocktakeConfirmSheet(state: ref.read(stocktakeControllerProvider)),
      );
      if (reviewed != true || !mounted) return;

      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.inventory_stocktakeConfirmFinalTitle),
          content: Text(l10n.inventory_stocktakeConfirmFinalBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.common_actionCancel),
            ),
            FilledButton(
              key: const Key('stocktake_confirm_final'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.inventory_stocktakeConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      final StockAdjustment saved = await controller.confirm(
        idempotencyKey: BkdIdempotentIntent().key,
      );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.inventory_stocktakeConfirmed(saved.docNo));
      context.go(AppRoutes.stocktake(saved.adjustmentId));
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(StocktakeController controller) async {
    final l10n = AppLocalizations.of(context);
    final String? reason = await showBkdReasonDialog(
      context: context,
      title: l10n.inventory_stocktakeCancelDraft,
      message: l10n.inventory_stocktakeCancelBody,
      confirmLabel: l10n.inventory_stocktakeCancelDraft,
    );
    if (reason == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final StockAdjustment cancelled = await controller.cancel(
        reason: reason,
        idempotencyKey: BkdIdempotentIntent().key,
      );
      if (!mounted) return;
      BkdSnackBars.success(context, l10n.inventory_stocktakeCancelled(cancelled.docNo));
      context.go(AppRoutes.stocktake(cancelled.adjustmentId));
    } on AppFailure catch (failure) {
      if (!mounted) return;
      BkdSnackBars.error(context, ErrorMessageResolver(l10n).forFailure(failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _discard(StocktakeController controller) async {
    final l10n = AppLocalizations.of(context);
    final bool? discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.inventory_stocktakeDiscard),
        content: Text(l10n.inventory_stocktakeDiscardBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.common_actionCancel),
          ),
          FilledButton(
            key: const Key('stocktake_discard_confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.inventory_stocktakeDiscard),
          ),
        ],
      ),
    );
    if (discard != true) return;

    await controller.discard();
    if (!mounted) return;
    for (final fields in _fields.values) {
      fields.dispose();
    }
    _fields.clear();
    _reason.clear();
  }

  /// A count at up to three places, or null when the text is not one yet.
  Quantity? _parse(String text) {
    final String raw = text.trim();
    if (raw.isEmpty) return null;
    if (!RegExp(r'^\d{1,15}(\.\d{1,3})?$').hasMatch(raw)) return null;
    return Quantity.parse(raw);
  }
}
