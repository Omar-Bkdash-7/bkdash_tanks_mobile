# 03 — Sales

## Customers
List/search (`GET /customers`, filters: `search`, `type`, `status`, `priceListId`, `includeMerged`) → detail (snapshot: code, type, status, contact, price list, credit limit, payment terms, tax number, notes). Actions (`sales:write`): create/edit; **approve** `PENDING_APPROVAL` customers (unlocks the customer app); **merge** (destructive: pick survivor, typed reason, confirmation); **opening balance** (amount, currency, date, reason). Statement per currency with range and CSV share.

## Price lists
Browse lists and tiers; edit tiers (`minQty → unitPrice`), add/remove items. Prices are `UnitPrice` (≤ 6 dp).

## Orders
List filters: `customerId`, `status`, `source` (`STAFF` / `CUSTOMER_APP`), `search`; customer-app orders highlighted in the action queue. Staff create `DRAFT`; customer orders arrive `REQUESTED`. Actions: **confirm**, **reject** (reason shown to the customer), **cancel** (reason). Show `reservationStatus` (`PENDING/APPLIED/FAILED`) with plain language; `FAILED` explains what to do (contact customer / retry later).

## Invoices
Create from an order or directly: customer, currency + `fxRate` (prefilled from P0.3), lines (item picker, quantity, price from list; manual price only with `sales:override-price` + reason), discount/tax/delivery. **Confirm** is a saga: `CONFIRMING → CONFIRMED | REJECTED`; the screen stays on `ProcessingBanner` (poll `GET /invoices/:id`: 1.5 s → 5 s backoff, up to 60 s, then “still processing — we keep checking”); `REJECTED` shows the reason (stock, credit limit…) and offers fixes; credit override only with `sales:override-credit` + reason. Cancel needs a reason and `sales:write`.

## Payments
Record payment (`sales:pay`): customer, account, tender currency/amount, settle amount, `fxRate`, allocation (auto or choose invoices — **confirm** the contract in S3.1). Always show tender, settle, rate and resulting allocation. Void (`sales:pay`) needs a reason and shows consequences first.

## Cash sale (`POST /payments/cash-sale`, needs `sales:pay` + `sales:write`)
Counter flow: scan/search items → quantities → total (dual currency) → tender → change → confirm → receipt. Optimised for speed: large targets, last-used currency, haptic scan feedback, no confirmation dialogs except the final one.

## Returns
Create from an invoice (select lines, quantity, reason); statuses with `inventoryStatus`; **retry** when inventory application failed.

## Receipts and sharing
Render-to-image PDF (Flutter text engine guarantees correct Arabic shaping) for payment receipt, cash sale, statement; share sheet. A native text PDF is evaluated in S3.5 only if shaping is proven correct.

## Error highlights
`insufficient_stock`, credit-limit refusals, `payments_allocated` (cannot void), version conflicts → refresh-and-merge sheet, 429 → countdown.
