# 01 — Staff app summary

## Personas
| Persona | Typical permissions | Core jobs |
|---|---|---|
| Owner/Admin | all, `users:manage` | dashboard, approvals, reports, users |
| Sales clerk | `sales:read/write/confirm/pay` | customers, orders, invoices, payments, cash sale |
| Sales manager | + `sales:void`, `override-price`, `override-credit` | overrides, voids, returns |
| Warehouse | `inventory:read/adjust` | stock, stocktake, items |
| Purchasing | `procurement:read/write/pay` | suppliers, purchase invoices, payments |
| Production supervisor | `production:read/write` | runs, BOMs, fuel |
| HR/payroll | `hr:read/write`, `payroll:approve/pay` | attendance, adjustments, payroll |
| Accountant | `finance:read/write`, `reports:read`, `rates:write`, `costs:read` | accounts, expenses, transfers, rates, reports |

## Scope (v1)
Everything the gateway exposes to staff except the audit log (no route): ~125 staff routes across sales, inventory, procurement, production, HR, finance, reports and admin.

## Non-goals (v1)
Offline financial writes · Bluetooth/thermal printing · tablet-specific layouts · push (needs P0.7) · audit viewer · bulk import (CLI on the backend).

## Principles
Show only what the user may do (claims) and still handle 403 · the server computes, the app presents · irreversible actions need a reason and a confirmation · documents are state machines — status is always visible · fast paths for daily high-frequency tasks (cash sale, attendance, stocktake).

## Success metrics
Task time for top journeys (cash sale ≤ 45 s, attendance roll-call for 30 workers ≤ 2 min, stocktake line ≤ 5 s with scan) · crash-free ≥ 99.5 % · zero duplicate postings (idempotency) · all permission combinations render without dead buttons.
