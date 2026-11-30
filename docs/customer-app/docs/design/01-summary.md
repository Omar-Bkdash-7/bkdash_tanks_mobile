# 01 — Customer app summary

## Personas
- **Wholesale buyer (owner/purchasing)**: orders tank cartons/pallets for a shop or project, often on a phone in the field; cares about price per currency, availability, delivery date, and what he owes.
- **Shop employee**: places repeat orders from a known list.

## Jobs to be done
Find a product and its price tier fast · place an order without calling · know the status of my orders · know my balance and statement · stay logged in safely.

## Scope (v1)
Register/login (email OTP) · account gates (preparing / pending approval / blocked) · catalogue (search, currency, tiers, availability) · cart · checkout (pickup/delivery, note, date) · orders list/detail/status · reorder · statement per currency with CSV share · profile/settings · account deletion (store requirement, needs P0.8) · notifications (polling now, push when P0.7).

## Non-goals (v1)
Online payment · invoices/payments lists (needs P0.6) · price negotiation · chat · images (backend has none) · tablets-specific layouts.

## Principles
The app never computes authoritative prices — it shows catalogue prices and clearly labels totals as **estimates** until the factory confirms · never promises stock · every failure explains what to do next in Arabic · the app is useful even when the account is pending (explains what happens next).

## Success metrics
Registration → first order conversion · order submission error rate < 2 % · crash-free sessions ≥ 99.5 % · median time catalogue → submit ≤ 3 min · zero privileged-field submissions (P0.5).
