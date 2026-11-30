# 04 — Inventory and procurement

## Items and stock
Item types: `RAW_MATERIAL`, `CONSUMABLE`, `FINISHED_GOOD`, `TRADED_GOOD`. List/search with type and category filters (barcode search: **confirm** whether `search` matches barcode, otherwise needs P0.6); detail with balances. `GET /stock/balances` (on hand / reserved / available), `GET /stock/ledger` (item, date range, movement type, paged), `POST /stock/availability` (multi-item quick check).
Manage (`inventory:adjust`): create/edit/archive items, categories; units are read-only (`GET /units`). Map `duplicate_barcode` to the field. Camera scanning via `mobile_scanner` (permission rationale in ar/en; manual entry fallback).

## Stocktake / stock adjustments
`POST /stock-adjustments` creates a draft; `PATCH` edits (with `version`); `confirm` (Idempotency-Key; saga status) or `cancel` (reason).
UX: scan item → counted quantity → system quantity and difference shown → reason per line; the draft is saved **locally** continuously and synced on “Save draft”; confirmation shows a summary of increases/decreases and requires a final confirmation. Scan loop: debounce duplicates, haptic + sound feedback, “unknown barcode” sheet.

## Suppliers
List/detail/create/edit/deactivate; opening balance; statement per currency (CSV share).

## Purchase invoices
Draft create/edit (supplier, currency + `fxRate`, lines: item, quantity, unit cost); **confirm** (saga → `inventoryStatus` PENDING/APPLIED/FAILED), **cancel** (reason), **retry** when inventory application failed. Unit costs and cost totals appear only with `costs:read`.

## Supplier payments
Create (`procurement:pay`): supplier, account, amount/currency, fx, allocation; void with reason; list/detail.

## Errors highlights
`insufficient_stock` on adjustments, negative stock refusals, version conflicts on draft edits, duplicate barcode, saga `FAILED` with retry.
