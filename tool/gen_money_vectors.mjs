#!/usr/bin/env node
// Generates `packages/money/test/fixtures/money-vectors.json` from the backend's
// own money library, so the Dart types are compared with the server's arithmetic
// instead of with a second hand-written copy of the same rules.
//
//   cd bkdash_backend
//   npx tsc --ignoreConfig --outDir "$TMP/money" --module commonjs \
//     --target es2022 --skipLibCheck libs/money/src/index.ts
//   cd ../bkdash_frontend
//   node tool/gen_money_vectors.mjs "$TMP/money" [backend-commit]
//
// The compiled directory needs `decimal.js` resolvable (it is used straight from
// the backend's node_modules when the temp directory lives inside the checkout,
// or copied next to the output). CI never runs this: it reads the committed
// fixture.
import { createRequire } from 'node:module';
import { execFileSync } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const out = resolve(here, '../packages/money/test/fixtures/money-vectors.json');
const compiled = process.argv[2];
if (!compiled) {
  console.error('usage: node tool/gen_money_vectors.mjs <compiled-money-lib-dir> [backend-commit]');
  process.exit(64);
}

const require = createRequire(import.meta.url);
const money = require(resolve(compiled, 'index.js'));

const commit =
  process.argv[3] ??
  (() => {
    try {
      return execFileSync('git', ['-C', resolve(here, '../../bkdash_backend'), 'rev-parse', '--short', 'HEAD'], {
        encoding: 'utf8',
      }).trim();
    } catch {
      return '';
    }
  })();

const BASE = { code: 'SYP', decimals: 0 };
const SECONDARY = { code: 'USD', decimals: 2 };
money.configureMoney({ base: BASE, secondary: SECONDARY });

const money_ = (amount, currency) => new money.Money(amount, currency).toString();
const qty = (value) => new money.Quantity(value).toString();

const vectors = {
  _comment:
    'Generated from the backend libs/money by tool/gen_money_vectors.mjs — do not edit by hand.',
  source: 'bkdash_backend/libs/money',
  sourceCommit: commit,
  config: { base: BASE, secondary: SECONDARY },
  rounding: ['1000.005', '1.005', '2.675', '0.004', '-1.005', '1250', '0'].map((input) => ({
    input,
    currency: SECONDARY.code,
    api: money_(input, SECONDARY.code),
  })),
  roundingBase: ['0.5', '1.5', '1500.4'].map((input) => ({
    input,
    currency: BASE.code,
    api: money_(input, BASE.code),
  })),
  quantities: ['1.333', '3', '0.001', '12.5'].map((input) => ({ input, api: qty(input) })),
  lineTotal: [
    { quantity: '3', price: '1.005', currency: SECONDARY.code },
    { quantity: '1.333', price: '2.50', currency: SECONDARY.code },
    { quantity: '0.001', price: '1234567.891', currency: SECONDARY.code },
  ].map((c) => ({
    ...c,
    api: money.lineTotal(new money.Quantity(c.quantity), new money.Money(c.price, c.currency)).toString(),
  })),
  documentTotals: [
    { currency: SECONDARY.code, lines: ['3.02'], discount: '0.02', deliveryFee: '1', tax: '0' },
    { currency: SECONDARY.code, lines: ['0.005', '0.005'], discount: '0', deliveryFee: '0', tax: '0' },
    { currency: SECONDARY.code, lines: [] },
    { currency: BASE.code, lines: ['1000', '2500'], discount: '500' },
  ].map((c) => ({
    ...c,
    api: money
      .documentTotals(
        c.currency,
        c.lines.map((line) => new money.Money(line, c.currency)),
        c.discount ?? 0,
        c.deliveryFee ?? 0,
        c.tax ?? 0,
      )
      .toString(),
  })),
  toBase: [
    { amount: '1000', currency: SECONDARY.code, fxRate: '15000', baseCurrency: BASE.code },
    { amount: '1.005', currency: SECONDARY.code, fxRate: '15000', baseCurrency: BASE.code },
    { amount: '2500', currency: BASE.code, fxRate: '1', baseCurrency: BASE.code },
  ].map((c) => ({
    ...c,
    api: money.toBase(new money.Money(c.amount, c.currency), c.fxRate, c.baseCurrency).toString(),
  })),
  convertSettle: [
    {
      tender: '7500000',
      tenderCurrency: BASE.code,
      tenderFxRate: '1',
      settleCurrency: SECONDARY.code,
      settleFxRate: '15000',
    },
    {
      tender: '7500',
      tenderCurrency: SECONDARY.code,
      tenderFxRate: '1',
      settleCurrency: SECONDARY.code,
      settleFxRate: '1',
    },
    {
      tender: '100',
      tenderCurrency: SECONDARY.code,
      tenderFxRate: '15000',
      settleCurrency: BASE.code,
      settleFxRate: '1',
    },
  ].map((c) => ({
    ...c,
    api: money
      .convertSettle(
        new money.Money(c.tender, c.tenderCurrency),
        c.tenderFxRate,
        c.settleCurrency,
        c.settleFxRate,
      )
      .toString(),
  })),
  errors: {
    currencyMismatch: (() => {
      try {
        new money.Money('1', SECONDARY.code).add(new money.Money('1', BASE.code));
        return '';
      } catch (error) {
        return String(error.message).split('—')[0].trim();
      }
    })(),
    unknownCurrency: (() => {
      try {
        new money.Money('1', 'EUR');
        return '';
      } catch (error) {
        return String(error.message).split('—')[0].trim();
      }
    })(),
    nonPositiveRate: (() => {
      try {
        money.toBase(new money.Money('1', SECONDARY.code), '0', BASE.code);
        return '';
      } catch (error) {
        return String(error.message).split('(')[0].trim();
      }
    })(),
  },
};

mkdirSync(dirname(out), { recursive: true });
writeFileSync(out, `${JSON.stringify(vectors, null, 2)}\n`);
console.log(`wrote ${out} from ${commit || 'unknown commit'}`);
