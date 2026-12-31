# 02 — Flows and screens

## Navigation map
```
Splash/bootstrap ─ config + min-version gate ─ session restore
 ├─ unauthenticated: Welcome → Register → OTP  |  Welcome → Login → OTP
 └─ authenticated → account gate
      ├─ preparing (customer not provisioned yet)
      ├─ pending approval
      ├─ blocked
      └─ ACTIVE shell (bottom nav): Catalogue · Orders · Statement · Account
           Catalogue → Item detail → Cart → Checkout → Review → Order detail
           Orders → Order detail
```

## Screens
| Screen | API | Key behaviours |
|---|---|---|
| Onboarding | — | three illustrated pages, skip/get started, shown once; device language applies |
| Welcome | — | sign in / create account; legal links from config |
| Register | `POST /auth/register` | email, full name, phone (E.164, +963 default), validation like backend; existing email → suggest login |
| Login + OTP | `POST /auth/otp/request`, `/verify` | cooldown from config, attempts/lockout messages, 429 `Retry-After`, autofill |
| Preparing | `GET /me` (P0.5) | polls with backoff (2 s → 10 s, up to ~60 s), then “taking longer than usual” + retry |
| Pending / Blocked | `GET /me` | explanation, pull-to-refresh, contact factory from config |
| Catalogue | `GET /me/catalog?currency&search&limit&offset` | currency switch, debounced search, paging, availability badge, “from X” tier hint |
| Item detail | catalogue item | tier table, quantity stepper (≤ 3 dp), estimated line total, add to cart |
| Cart | local | one line per item, persisted per user; currency switch and open reprice every line in the selected currency through the catalogue's official-rate conversion, price/availability revalidation, ≤ 100 lines |
| Checkout | local → `POST /me/orders` | pickup/delivery; delivery needs address + contact name + phone; requested date (factory-tz, not in the past); note; review with “estimate” disclaimer |
| Orders | `GET /me/orders?status&search` | status chips, paging, auto-refresh while visible if any non-terminal order; tab badge counts statuses moved since the list was last seen (C4.3) |
| Order detail | `GET /me/orders/:id` | timeline, lines, totals, reject reason, human text for `reservationStatus` |
| Statement | `GET /me/statement?currency&from&to&format` | presets (month, 30/90 days, custom), opening/closing balance, running balance, CSV share |
| Account | `GET /me` | read-only profile identifiers, language and appearance (system/light/dark), text-size hint, support contact and legal links from config, logout, diagnostics (version, env, support code), delete account (C4.4, below) |
| Delete account | `DELETE /me`, `POST /auth/otp/request`, `/verify` | explanation (anonymised profile, retained financial history, ended sessions), e-mail OTP re-authentication checked against the session's user, balance/open-order refusals with their codes, final confirmation, full local wipe and sign-out |

## Order submission contract
Send only `currency`, `deliveryMethod`, delivery fields, `requestedDeliveryDate`, `customerNote`, `lines[{itemId, quantity}]`. Never send prices, discounts, fees, tax, fx rate or internal notes. Double-tap guard + `Idempotency-Key` if the contract requires it (**confirm** in C0.2). Clear the cart only after a 201.

## Error mapping highlights
unknown item / no price → refresh catalogue and mark lines; customer not active → route to the account gate; 429 → countdown; network → keep cart, offer retry; support code on every unexpected error.
