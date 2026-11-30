# 07 — Finance and reports

## Accounts and balances
List accounts with balances per currency (`finance:read`); create account (`finance:write`: name, type, currency).

## Expenses
Categories (`GET /expense-categories`); record expense (`finance:write`): account, category, amount, currency, date, note; detail by id. The **list** needs `GET /expenses` (P0.6); until then the app shows the expenses report breakdown and the just-created records.

## Transfers and currency exchange
Create transfer between accounts (detail by id; a list needs `GET /transfers`, P0.6); when currencies differ the screen shows the rate (current official rate from P0.3, deviation warning from `X-Rate-Deviation-Warning`), both amounts and the implied rate before confirming; Idempotency-Key.

## Exchange rates (needs P0.3)
Current rate visible in the finance module and used to prefill every FX form; history list; **add rate** (`rates:write`): rate, effective date, note; confirm dialog because it affects new documents.

## Reports (`reports:read`)
Profit & loss, cash flow, expenses by category, tank cost (`GET /reports/{profit-loss,cash-flow,expenses,tank-cost}`) with date range and currency selection; charts + table; CSV/PDF share (render-to-image PDF). Heavy responses parse off the UI isolate; show “as of” timestamp.

## Dashboard (`GET /dashboard`, `reports:read`)
Cards: receivables, payables, stock value, cash, today’s sales. Each section can be **unavailable** independently (a downstream service may be down): render that card as “temporarily unavailable” with retry, never fail the whole screen. Cache 60 s; pull-to-refresh; currency toggle.

## Errors highlights
Insufficient account balance policies (**confirm**), rate missing for date, report range too large (422).
