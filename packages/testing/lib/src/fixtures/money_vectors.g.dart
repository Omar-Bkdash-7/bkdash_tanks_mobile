// GENERATED CODE - DO NOT MODIFY BY HAND.
//
// Generated from `packages/money/test/fixtures/money-vectors.json` by
// `dart run tool/gen_money_fixtures.dart`. Run it with `--check` to verify.
// ignore_for_file: lines_longer_than_80_chars
// dart format off

import 'money_fixtures.dart';

/// The golden vectors generated from the backend `libs/money`.
const MoneyVectors moneyVectors = MoneyVectors(
  sourceCommit: 'eb46c3e',
  baseCurrency: 'SYP',
  baseDecimals: 0,
  secondaryCurrency: 'USD',
  secondaryDecimals: 2,
  rounding: [
    RoundingCase(input: '1000.005', currency: 'USD', api: '1000.01'),
    RoundingCase(input: '1.005', currency: 'USD', api: '1.01'),
    RoundingCase(input: '2.675', currency: 'USD', api: '2.68'),
    RoundingCase(input: '0.004', currency: 'USD', api: '0.00'),
    RoundingCase(input: '-1.005', currency: 'USD', api: '-1.01'),
    RoundingCase(input: '1250', currency: 'USD', api: '1250.00'),
    RoundingCase(input: '0', currency: 'USD', api: '0.00'),
  ],
  roundingBase: [
    RoundingCase(input: '0.5', currency: 'SYP', api: '1'),
    RoundingCase(input: '1.5', currency: 'SYP', api: '2'),
    RoundingCase(input: '1500.4', currency: 'SYP', api: '1500'),
  ],
  quantities: [
    QuantityCase(input: '1.333', api: '1.333'),
    QuantityCase(input: '3', api: '3'),
    QuantityCase(input: '0.001', api: '0.001'),
    QuantityCase(input: '12.5', api: '12.5'),  ],
  lineTotal: [
    LineTotalCase(quantity: '3', price: '1.005', currency: 'USD', api: '3.03'),
    LineTotalCase(quantity: '1.333', price: '2.50', currency: 'USD', api: '3.33'),
    LineTotalCase(quantity: '0.001', price: '1234567.891', currency: 'USD', api: '1234.57'),  ],
  documentTotals: [
    DocumentTotalsCase(currency: 'USD', lines: ['3.02'], discount: '0.02', deliveryFee: '1', tax: '0', api: '4.00'),
    DocumentTotalsCase(currency: 'USD', lines: ['0.005', '0.005'], discount: '0', deliveryFee: '0', tax: '0', api: '0.02'),
    DocumentTotalsCase(currency: 'USD', lines: [], api: '0.00'),
    DocumentTotalsCase(currency: 'SYP', lines: ['1000', '2500'], discount: '500', api: '3000'),  ],
  toBase: [
    ToBaseCase(amount: '1000', currency: 'USD', fxRate: '15000', baseCurrency: 'SYP', api: '15000000'),
    ToBaseCase(amount: '1.005', currency: 'USD', fxRate: '15000', baseCurrency: 'SYP', api: '15150'),
    ToBaseCase(amount: '2500', currency: 'SYP', fxRate: '1', baseCurrency: 'SYP', api: '2500'),  ],
  convertSettle: [
    SettleCase(tender: '7500000', tenderCurrency: 'SYP', tenderFxRate: '1', settleCurrency: 'USD', settleFxRate: '15000', api: '500.00'),
    SettleCase(tender: '7500', tenderCurrency: 'USD', tenderFxRate: '1', settleCurrency: 'USD', settleFxRate: '1', api: '7500.00'),
    SettleCase(tender: '100', tenderCurrency: 'USD', tenderFxRate: '15000', settleCurrency: 'SYP', settleFxRate: '1', api: '1500000'),  ],
);
