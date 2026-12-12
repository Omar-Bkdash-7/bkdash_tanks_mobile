import 'package:bkdash_money/bkdash_money.dart';
import 'package:bkdash_staff/features/inventory/application/availability_controller.dart';
import 'package:bkdash_staff/features/inventory/application/inventory_providers.dart';
import 'package:bkdash_staff/features/inventory/domain/item.dart';
import 'package:bkdash_staff/features/inventory/domain/stock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_fakes.dart';

final Item _tank = Item.fromJson(itemRow());

ProviderContainer _container(FakeStock stock) {
  final container = ProviderContainer(
    overrides: <Override>[stockRepositoryProvider.overrideWithValue(stock)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('the check request', () {
    test('every quantity travels as a decimal string', () async {
      final stock = FakeStock();
      final container = _container(stock);
      final controller = container.read(availabilityControllerProvider.notifier);

      controller.add(_tank, Quantity.parse('3'));
      await container.read(availabilityControllerProvider.notifier).check();

      expect(stock.lastAvailability, hasLength(1));
      expect(stock.lastAvailability.single.itemId, 'i-1');
      expect(stock.lastAvailability.single.quantity.toApiString(), '3');
      expect(stock.lastAvailability.single.toJson()['quantity'], '3');
    });

    test('a repeated item raises its line instead of adding a second one', () {
      final container = _container(FakeStock());
      final controller = container.read(availabilityControllerProvider.notifier);

      controller.add(_tank, Quantity.parse('2'));
      controller.add(_tank, Quantity.parse('3'));

      final AvailabilityState state = container.read(availabilityControllerProvider);
      expect(state.lines, hasLength(1));
      expect(state.lines.single.quantity, Quantity.parse('5'));
    });

    test('no line means no request', () async {
      final stock = FakeStock();
      final container = _container(stock);

      await container.read(availabilityControllerProvider.notifier).check();

      expect(container.read(availabilityControllerProvider).canCheck, isFalse);
      expect(stock.lastAvailability, isEmpty);
    });
  });

  group('the answer', () {
    test('a shortage is the requested quantity minus the available one', () {
      final AvailabilityLine line = AvailabilityLine.fromJson(<String, Object?>{
        'itemId': 'i-1',
        'sku': 'TANK-1000',
        'onHand': '10',
        'reserved': '2',
        'available': '8',
        'requested': '12',
        'sufficient': false,
      });

      expect(line.shortage, Quantity.parse('4'));
      expect(line.sufficient, isFalse);
    });

    test('a covered line has no shortage', () {
      final AvailabilityLine line = AvailabilityLine.fromJson(<String, Object?>{
        'itemId': 'i-1',
        'sku': 'TANK-1000',
        'onHand': '10',
        'reserved': '0',
        'available': '10',
        'requested': '4',
        'sufficient': true,
      });

      expect(line.shortage, Quantity.parse('0'));
    });

    test('the result keeps the server verdict on the whole check', () {
      final AvailabilityResult result = AvailabilityResult.fromJson(<String, Object?>{
        'lines': <Object?>[],
        'allSufficient': false,
      });

      expect(result.allSufficient, isFalse);
    });

    test('a short answer reaches the state with its line', () async {
      final stock = FakeStock()..allSufficient = false;
      final container = _container(stock);
      final controller = container.read(availabilityControllerProvider.notifier);
      controller.add(_tank, Quantity.parse('4'));

      await controller.check();

      final AvailabilityState state = container.read(availabilityControllerProvider);
      expect(state.result, isNotNull);
      expect(state.itemFor('i-1')?.name, 'Tank 1000 L');
    });
  });
}
