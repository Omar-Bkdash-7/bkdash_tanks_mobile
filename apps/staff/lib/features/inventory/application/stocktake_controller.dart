import 'dart:async';

import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/stocktake_draft_store.dart';
import '../domain/item.dart';
import '../domain/stock.dart';
import '../domain/stock_adjustment.dart';
import 'inventory_providers.dart';

/// What a scan found.
sealed class ScanResult {
  const ScanResult();
}

/// The item was added, or its line was raised by [quantity].
final class ScanMatched extends ScanResult {
  const ScanMatched({required this.item, required this.quantity, required this.systemQty});

  final Item item;
  final Quantity quantity;
  final Quantity systemQty;
}

/// Nothing matched the typed term; the screen offers manual entry.
final class ScanUnknown extends ScanResult {
  const ScanUnknown(this.term);

  final String term;
}

/// The item matched but has no stock record, which the server refuses to count.
final class ScanUncountable extends ScanResult {
  const ScanUncountable(this.item);

  final Item item;
}

/// The stocktake draft on this device (S4.5).
final class StocktakeState {
  const StocktakeState({
    this.lines = const <StocktakeLine>[],
    this.type = AdjustmentType.stocktake,
    this.businessDate,
    this.reason,
    this.adjustmentId,
    this.version,
    this.restoring = true,
    this.saving = false,
    this.confirming = false,
    this.restored = false,
    this.failure,
  });

  final List<StocktakeLine> lines;
  final AdjustmentType type;
  final BusinessDate? businessDate;
  final String? reason;

  /// The server's draft, once it exists; null while the count is only local.
  final String? adjustmentId;
  final int? version;

  final bool restoring;
  final bool saving;
  final bool confirming;

  /// A draft was resumed from the device at launch.
  final bool restored;
  final AppFailure? failure;

  int get countedCount => lines.where((line) => line.countedQty != null).length;

  Quantity get totalIncrease => _sum((delta) => delta > Decimal.zero);

  Quantity get totalDecrease => _sum((delta) => delta < Decimal.zero);

  int get increaseCount =>
      lines.where((line) => (line.difference?.value ?? Decimal.zero) > Decimal.zero).length;

  int get decreaseCount =>
      lines.where((line) => (line.difference?.value ?? Decimal.zero) < Decimal.zero).length;

  Quantity _sum(bool Function(Decimal) keep) => Quantity(
    lines.fold(
      Decimal.zero,
      (sum, line) =>
          keep(line.difference?.value ?? Decimal.zero) ? sum + line.difference!.value : sum,
    ),
  );

  StocktakeState copyWith({
    List<StocktakeLine>? lines,
    AdjustmentType? type,
    BusinessDate? businessDate,
    String? reason,
    String? adjustmentId,
    int? version,
    bool? restoring,
    bool? saving,
    bool? confirming,
    bool? restored,
    AppFailure? failure,
    bool clearFailure = false,
  }) {
    return StocktakeState(
      lines: lines ?? this.lines,
      type: type ?? this.type,
      businessDate: businessDate ?? this.businessDate,
      reason: reason ?? this.reason,
      adjustmentId: adjustmentId ?? this.adjustmentId,
      version: version ?? this.version,
      restoring: restoring ?? this.restoring,
      saving: saving ?? this.saving,
      confirming: confirming ?? this.confirming,
      restored: restored ?? this.restored,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

final stocktakeControllerProvider = NotifierProvider<StocktakeController, StocktakeState>(
  StocktakeController.new,
);

/// The counting loop of design/04 (S4.5): scan, count, see the difference.
///
/// Every change is written to the device at once, so a kill cannot lose a
/// count; the server draft is written on "Save draft", and only a save makes a
/// confirmation possible. A confirmation carries the idempotency key of the
/// intent, so a timed-out tap is retried, never repeated.
final class StocktakeController extends Notifier<StocktakeState> {
  String? _userId;

  @override
  StocktakeState build() {
    _userId = ref.watch(inventoryUserIdProvider);
    Future<void>.microtask(restore);
    return const StocktakeState();
  }

  /// Reads the device's draft, if there is one.
  Future<void> restore() async {
    final String? userId = _userId;
    if (userId == null) {
      state = state.copyWith(restoring: false);
      return;
    }
    try {
      final StocktakeDraftRecord? record = await ref.read(stocktakeDraftStoreProvider).read(userId);
      if (!ref.mounted) return;
      if (record == null || record.isEmpty) {
        state = const StocktakeState(restoring: false);
        return;
      }
      state = StocktakeState(
        lines: record.lines,
        reason: record.reason,
        businessDate: _tryDate(record.businessDate),
        adjustmentId: record.adjustmentId,
        version: record.version,
        restoring: false,
        restored: true,
      );
    } on Object catch (error, stackTrace) {
      if (!ref.mounted) return;
      _log('could not restore the stocktake draft', error, stackTrace);
      state = const StocktakeState(restoring: false);
    }
  }

  /// Finds the item [term] names and adds it with [quantity] counted.
  ///
  /// The contract's `search` matches a name or a SKU; a barcode is not a
  /// documented match, so an unmatched term is reported as unknown instead of
  /// being guessed. A repeated item raises its line.
  Future<ScanResult> scan(String term, {Quantity? quantity}) async {
    final String trimmed = term.trim();
    if (trimmed.isEmpty) return const ScanUnknown('');
    final Item? item = await _findItem(trimmed);
    if (item == null) return ScanUnknown(trimmed);

    // The system quantity comes from the check route: balances has no `itemId`
    // filter, and the check takes the id in its body.
    final AvailabilityResult result = await ref.read(stockRepositoryProvider).availability(
      <AvailabilityRequestLine>[
        AvailabilityRequestLine(itemId: item.itemId, quantity: Quantity(Decimal.one)),
      ],
    );
    AvailabilityLine? line;
    for (final candidate in result.lines) {
      if (candidate.itemId == item.itemId) line = candidate;
    }
    if (line == null) return ScanUncountable(item);

    final Quantity counted = quantity ?? Quantity(Decimal.one);
    addLine(
      StocktakeLine(
        itemId: item.itemId,
        sku: item.sku,
        name: item.name,
        unitCode: item.unitCode,
        systemQty: line.onHand,
      ),
      counted: counted,
    );
    return ScanMatched(item: item, quantity: counted, systemQty: line.onHand);
  }

  /// Adds a counted line; a repeated item keeps one line and takes the count.
  void addLine(StocktakeLine line, {Quantity? counted}) {
    final List<StocktakeLine> next = <StocktakeLine>[...state.lines];
    final int index = next.indexWhere((existing) => existing.itemId == line.itemId);
    if (index == -1) {
      next.add(counted == null ? line : line.copyWith(countedQty: counted));
    } else {
      next[index] = next[index].copyWith(countedQty: counted ?? line.countedQty);
    }
    _setLines(next);
  }

  void setCounted(String itemId, Quantity? counted) {
    _setLines(<StocktakeLine>[
      for (final line in state.lines)
        if (line.itemId == itemId) line.copyWith(countedQty: counted) else line,
    ]);
  }

  void setNote(String itemId, String note) {
    _setLines(<StocktakeLine>[
      for (final line in state.lines)
        if (line.itemId == itemId) line.copyWith(note: note) else line,
    ]);
  }

  void removeLine(String itemId) {
    _setLines(<StocktakeLine>[
      for (final line in state.lines)
        if (line.itemId != itemId) line,
    ]);
  }

  void setType(AdjustmentType type) {
    state = state.copyWith(type: type);
    unawaited(_persist());
  }

  void setBusinessDate(BusinessDate date) {
    state = state.copyWith(businessDate: date);
    unawaited(_persist());
  }

  void setReason(String reason) {
    state = state.copyWith(reason: reason);
    unawaited(_persist());
  }

  /// Writes the draft to the server, creating it the first time.
  ///
  /// Throws [AppFailure] so the caller can show it; a version the server no
  /// longer holds answers `version_conflict`, and the screen offers a reload.
  Future<StockAdjustment> saveDraft({required String idempotencyKey}) async {
    final BusinessDate date =
        state.businessDate ?? BusinessDate.fromDateTime(ref.read(clockProvider).now());
    final List<AdjustmentLineWrite> lines = _writes();
    if (lines.isEmpty) {
      throw const BusinessFailure('stocktake_no_lines');
    }
    state = state.copyWith(saving: true, clearFailure: true);
    try {
      final String? adjustmentId = state.adjustmentId;
      final StockAdjustment saved = adjustmentId == null
          ? await ref
                .read(adjustmentsRepositoryProvider)
                .create(
                  AdjustmentCreate(
                    type: state.type,
                    businessDate: date,
                    reason: state.reason,
                    lines: lines,
                  ),
                  idempotencyKey: idempotencyKey,
                )
          : await ref
                .read(adjustmentsRepositoryProvider)
                .update(
                  adjustmentId,
                  AdjustmentUpdate(
                    expectedVersion: state.version ?? 1,
                    businessDate: date,
                    reason: state.reason,
                    lines: lines,
                  ),
                  idempotencyKey: idempotencyKey,
                );
      if (!ref.mounted) return saved;
      state = state.copyWith(
        saving: false,
        adjustmentId: saved.adjustmentId,
        version: saved.version,
        businessDate: saved.businessDate,
      );
      await _persist();
      return saved;
    } on Object catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          saving: false,
          failure: error is AppFailure ? error : UnknownFailure(cause: error),
        );
      }
      rethrow;
    }
  }

  /// Applies the count. A draft must exist first; the screen asks for a final
  /// confirmation before it calls this.
  Future<StockAdjustment> confirm({required String idempotencyKey}) async {
    final String? adjustmentId = state.adjustmentId;
    if (adjustmentId == null) {
      throw const BusinessFailure('stocktake_not_saved');
    }
    state = state.copyWith(confirming: true, clearFailure: true);
    try {
      final StockAdjustment confirmed = await ref
          .read(adjustmentsRepositoryProvider)
          .confirm(adjustmentId, idempotencyKey: idempotencyKey);
      if (!ref.mounted) return confirmed;
      state = state.copyWith(confirming: false, version: confirmed.version);
      await discard();
      return confirmed;
    } on Object catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          confirming: false,
          failure: error is AppFailure ? error : UnknownFailure(cause: error),
        );
      }
      rethrow;
    }
  }

  /// Cancels the server draft with a reason and forgets the local copy.
  Future<StockAdjustment> cancel({required String reason, required String idempotencyKey}) async {
    final String? adjustmentId = state.adjustmentId;
    if (adjustmentId == null) {
      throw const BusinessFailure('stocktake_not_saved');
    }
    state = state.copyWith(confirming: true, clearFailure: true);
    try {
      final StockAdjustment cancelled = await ref
          .read(adjustmentsRepositoryProvider)
          .cancel(adjustmentId, reason: reason, idempotencyKey: idempotencyKey);
      if (!ref.mounted) return cancelled;
      state = state.copyWith(confirming: false, version: cancelled.version);
      await discard();
      return cancelled;
    } on Object catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          confirming: false,
          failure: error is AppFailure ? error : UnknownFailure(cause: error),
        );
      }
      rethrow;
    }
  }

  /// Forgets the local draft; the server copy, if any, is untouched.
  Future<void> discard() async {
    final String? userId = _userId;
    state = const StocktakeState(restoring: false);
    if (userId == null) return;
    try {
      await ref.read(stocktakeDraftStoreProvider).clear(userId);
    } on Object catch (error, stackTrace) {
      _log('could not clear the stocktake draft', error, stackTrace);
    }
  }

  Future<Item?> _findItem(String term) async {
    final ItemPage page = await ref.read(itemsRepositoryProvider).list(search: term, limit: 1);
    return page.items.isEmpty ? null : page.items.first;
  }

  List<AdjustmentLineWrite> _writes() => <AdjustmentLineWrite>[
    for (var index = 0; index < state.lines.length; index++)
      AdjustmentLineWrite(
        itemId: state.lines[index].itemId,
        lineNo: index + 1,
        countedQty: state.lines[index].countedQty,
        note: state.lines[index].note,
      ),
  ];

  void _setLines(List<StocktakeLine> lines) {
    state = state.copyWith(lines: lines);
    unawaited(_persist());
  }

  Future<void> _persist() async {
    final String? userId = _userId;
    if (userId == null) return;
    try {
      await ref
          .read(stocktakeDraftStoreProvider)
          .write(
            userId,
            StocktakeDraftRecord(
              lines: state.lines,
              reason: state.reason,
              businessDate: state.businessDate?.iso8601,
              adjustmentId: state.adjustmentId,
              version: state.version,
            ),
          );
    } on Object catch (error, stackTrace) {
      _log('could not store the stocktake draft', error, stackTrace);
    }
  }

  void _log(String message, Object error, StackTrace stackTrace) {
    ref.read(loggerProvider).log(LogLevel.error, message, error: error, stackTrace: stackTrace);
  }

  /// A stored date this build cannot read is dropped, not fatal.
  static BusinessDate? _tryDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return BusinessDate.parse(raw);
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }
}
