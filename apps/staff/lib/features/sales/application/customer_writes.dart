import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/customers_repository.dart';
import '../domain/customer.dart';
import '../domain/statement.dart';
import 'customers_controller.dart';

/// The S2.2 writes: create, edit, approve, merge and the opening balance.
///
/// Each method takes the `Idempotency-Key` the button made, so a retry of the
/// same intent reaches the server with the key it already saw. Every method
/// throws the [AppFailure] the screen shows; none of them swallows one.
final class CustomerWrites {
  CustomerWrites(this._ref);

  final Ref _ref;

  CustomersSource get _source => _ref.read(customersRepositoryProvider);

  Future<Customer> create(CustomerWrite write, {required String idempotencyKey}) async {
    final Customer customer = await _source.create(write, idempotencyKey: idempotencyKey);
    unawaited(_ref.read(customersControllerProvider.notifier).refresh());
    return customer;
  }

  Future<Customer> update(
    String customerId,
    CustomerWrite write, {
    required String idempotencyKey,
  }) async {
    final Customer customer = await _source.update(
      customerId,
      write,
      idempotencyKey: idempotencyKey,
    );
    _afterWrite(customer.customerId);
    return customer;
  }

  Future<Customer> approve(
    String customerId, {
    required CustomerType type,
    String? priceListId,
    String locale = 'ar',
    required String idempotencyKey,
  }) async {
    final Customer customer = await _source.approve(
      customerId,
      type: type,
      priceListId: priceListId,
      locale: locale,
      idempotencyKey: idempotencyKey,
    );
    _afterWrite(customer.customerId);
    return customer;
  }

  Future<CustomerMergeResult> merge(
    String customerId, {
    required String intoCustomerId,
    required String idempotencyKey,
  }) async {
    final CustomerMergeResult result = await _source.merge(
      customerId,
      intoCustomerId: intoCustomerId,
      idempotencyKey: idempotencyKey,
    );
    _afterWrite(result.merged.customerId);
    _ref.invalidate(customerProvider(result.customer.customerId));
    return result;
  }

  Future<StatementEntry> openingBalance(
    String customerId,
    OpeningBalanceWrite write, {
    required String idempotencyKey,
  }) {
    return _source.openingBalance(customerId, write, idempotencyKey: idempotencyKey);
  }

  /// A write changes the customer and the row it shows in; both are re-read.
  void _afterWrite(String customerId) {
    _ref.invalidate(customerProvider(customerId));
    unawaited(_ref.read(customersControllerProvider.notifier).refresh());
  }
}

final customerWritesProvider = Provider<CustomerWrites>(CustomerWrites.new);
