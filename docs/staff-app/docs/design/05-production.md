# 05 — Production

## Entities
**Equipment** (kilns/machines): list/detail/create/edit. **BOM recipes**: components and quantities for a finished item; draft → **activate** (one active BOM per product — **confirm**); read-only for `production:read`. **Production runs**: plan → start → complete (actual output, consumption, waste) | cancel; `resend` (re-emit inventory effects when `FAILED`) and `reverse` (undo a completed run) need reasons and double confirmation. **Fuel usage**: record/list/void.

## Run screen (the core flow)
Header: run no., status chip, equipment, BOM, planned vs actual. Steps: Plan (BOM, planned quantity, equipment, date) → Start (timestamp) → Complete (output quantity, per-component actual consumption prefilled from BOM with variance highlighting, waste) → result with `inventoryStatus` via `ProcessingBanner`. Costs (material, fuel, per-unit) only with `costs:read`.

## Reports
`GET /production-runs/reports/{waste,output,fuel}` with date range; charts (bar/line, `fl_chart`) + table; CSV share.

## UX notes
Production supervisors use gloves/dirty hands: large controls, numeric keypad first, no precision-dependent gestures. Quantities use `Quantity` (≤ 3 dp).

## Errors highlights
BOM not active, insufficient components, run in wrong state (409), inventory `FAILED` → resend, reverse blocked by downstream consumption.
