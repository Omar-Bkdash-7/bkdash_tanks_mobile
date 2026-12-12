import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/item.dart';
import '../domain/stock.dart';
import 'inventory_providers.dart';

/// One line of the quick check: the item and how much of it is wanted.
final class AvailabilityDraftLine {
  const AvailabilityDraftLine({required this.item, required this.quantity});

  final Item item;
  final Quantity quantity;

  AvailabilityDraftLine withQuantity(Quantity quantity) =>
      AvailabilityDraftLine(item: item, quantity: quantity);
}

/// What the check tool shows: the lines it will send, the last answer, and
/// whether a check is running.
final class AvailabilityState {
  const AvailabilityState({
    this.lines = const <AvailabilityDraftLine>[],
    this.result,
    this.checking = false,
    this.failure,
    this.forbidden = false,
  });

  final List<AvailabilityDraftLine> lines;
  final AvailabilityResult? result;
  final bool checking;
  final AppFailure? failure;
  final bool forbidden;

  bool get canCheck => lines.isNotEmpty && !checking;

  /// The item behind an answer line, so a row can show its name.
  Item? itemFor(String itemId) {
    for (final line in lines) {
      if (line.item.itemId == itemId) return line.item;
    }
    return null;
  }
}

final availabilityControllerProvider = NotifierProvider<AvailabilityController, AvailabilityState>(
  AvailabilityController.new,
);

/// The multi-item check of design/04 (S4.3).
///
/// A scan of an item already on the list raises that line's quantity instead of
/// adding a second one: one item, one requested total. The check never reserves
/// anything — the answer says what the shelf holds right now.
final class AvailabilityController extends Notifier<AvailabilityState> {
  @override
  AvailabilityState build() => const AvailabilityState();

  /// Adds [quantity] of [item]; a repeated item adds to its existing line.
  void add(Item item, Quantity quantity) {
    if (quantity.value <= Decimal.zero) return;
    for (var index = 0; index < state.lines.length; index++) {
      final AvailabilityDraftLine line = state.lines[index];
      if (line.item.itemId != item.itemId) continue;
      final List<AvailabilityDraftLine> next = <AvailabilityDraftLine>[...state.lines];
      next[index] = line.withQuantity(Quantity(line.quantity.value + quantity.value));
      state = AvailabilityState(lines: next, result: state.result);
      return;
    }
    state = AvailabilityState(
      lines: <AvailabilityDraftLine>[
        ...state.lines,
        AvailabilityDraftLine(item: item, quantity: quantity),
      ],
      result: state.result,
    );
  }

  void setQuantity(String itemId, Quantity quantity) {
    state = AvailabilityState(
      lines: <AvailabilityDraftLine>[
        for (final line in state.lines)
          if (line.item.itemId == itemId) line.withQuantity(quantity) else line,
      ],
      result: state.result,
    );
  }

  void remove(String itemId) {
    state = AvailabilityState(
      lines: <AvailabilityDraftLine>[
        for (final line in state.lines)
          if (line.item.itemId != itemId) line,
      ],
      result: state.result,
    );
  }

  void clear() => state = const AvailabilityState();

  /// Sends every line in one request and keeps the answer.
  Future<void> check() async {
    if (!state.canCheck) return;
    state = AvailabilityState(lines: state.lines, checking: true);
    try {
      final AvailabilityResult result = await ref.read(stockRepositoryProvider).availability(
        <AvailabilityRequestLine>[
          for (final line in state.lines)
            AvailabilityRequestLine(itemId: line.item.itemId, quantity: line.quantity),
        ],
      );
      if (!ref.mounted) return;
      state = AvailabilityState(lines: state.lines, result: result);
    } on ForbiddenFailure {
      if (!ref.mounted) return;
      state = AvailabilityState(lines: state.lines, forbidden: true);
    } on AppFailure catch (failure) {
      if (!ref.mounted) return;
      state = AvailabilityState(lines: state.lines, failure: failure);
    } on Object catch (error, stackTrace) {
      if (!ref.mounted) return;
      ref
          .read(loggerProvider)
          .log(
            LogLevel.error,
            'could not check availability',
            error: error,
            stackTrace: stackTrace,
          );
      state = AvailabilityState(
        lines: state.lines,
        failure: UnknownFailure(cause: error),
      );
    }
  }
}
