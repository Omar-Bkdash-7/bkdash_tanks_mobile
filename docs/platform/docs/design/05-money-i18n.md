# 05 — Money, numbers, dates, localisation

## Types (`packages/money`)
| Type | Decimals | Notes |
|---|---|---|
| `Money(amount, currency)` | per currency (config) | amounts on documents |
| `UnitPrice` | ≤ 6 | catalog/price lists |
| `Quantity` | ≤ 3 | stock, lines |
| `Rate` | ≤ 6 | fx rates |
All wrap `Decimal` from the `decimal` package. No `double` anywhere in money paths (analyzer rule + CI grep). Parsing accepts only the API patterns in `03`; `toApiString()` emits the canonical form. Arithmetic needs an explicit rounding mode; the rounding rule must match the backend `libs/money` (shared golden vectors, P1.5).

## Dual currency (SYP / USD)
- Every document shows its currency, the `fxRate` used, and `totalBase` when currency ≠ base.
- Default `fxRate` = current official rate from the exchange-rate route (P0.3); the user may override only if the contract allows; a deviation shows a non-blocking warning bar driven by `X-Rate-Deviation-Warning`.
- Payments follow the backend tender/settle model: *tender* = amount handed over in the tender currency, *settle* = amount applied to the document currency at the stated rate. The UI always shows both numbers and the rate before submit; the server result is shown as truth afterwards. Use the backend payment example as a golden test.
- Customer app: prices are per-currency catalogs (`?currency=`); the cart holds one line per item and a currency switch reprices every line from the selected catalog (the server converts at the official rate), so an order is always in one currency.

## Input rules
Decimal keypad; accept both `.` and `،`/`,` as separator on input but normalise immediately; strip grouping separators; reject more decimals than the field allows *while typing*; never show scientific notation; selecting a field selects all. Amount fields display with grouping, store the canonical string.

## Display
One `MoneyFormatter` (in `l10n`) formats `Money`, `Quantity`, `Rate`, percent, dates and times. **Digits are always Latin `0-9`, in Arabic and English alike** — there is no numeral setting and no Eastern Arabic digit row — and only the formatters render numbers: do not rely on locale defaults, which differ by platform/ICU version. Negative amounts: minus sign + direction-safe wrapping (`LRM`/`RLM` handling) so `-1,500` does not flip in RTL.

## Dates and time
Business dates come from/are shown in the factory timezone (`config.timezone`); `BusinessDate` is a date-only value type; “today” = server `serverTime` in factory tz (offset-corrected), never device date. Timestamps display in factory tz with 24 h clock, relative time only for < 24 h.

## Localisation
- ARB files: `ar` (default) and `en`; keys by feature (`sales_invoice_confirmTitle`); ICU plurals (Arabic has 6 forms) — never string concatenation.
- RTL-safe layout: `EdgeInsetsDirectional`, `AlignmentDirectional`, `TextDirection`-aware icons (mirror arrows/chevrons, not logos/numbers), `start/end` not `left/right`.
- Error messages: every backend `code` has `ar` + `en` text (from P0.2 catalogue); a generated test fails when one is missing. Unknown codes fall back to a generic message + support code.
- Pseudo-locale and 1.3×/2.0× text scale goldens catch overflow.
- Phone numbers E.164 with a country picker defaulting to Syria (+963); email validated like the backend.
