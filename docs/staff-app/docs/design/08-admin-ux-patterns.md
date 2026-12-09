# 08 — Admin and shared UX patterns

## User administration (`users:manage` / ADMIN)
List users (`GET /users`, paged ≤ 100); create staff user (email, name, role, initial permissions); permissions editor: the 26 permissions grouped by module with job-role presets (applied then adjustable); suspend/activate (`PATCH /users/:id/status`); self-protection (cannot remove own admin rights or suspend self); show last-login if provided.

## Document pattern (all modules)
`DocumentScaffold`: number · status chip · `version` · currency/FX strip · lines · totals · actions bar (actions depend on status and claims).
- **Drafts** are editable; confirmed documents are read-only except allowed transitions.
- **Reason dialog** for cancel/void/reject/reverse (min length, stored with the action).
- **Version conflict** (409): sheet “changed by someone else” → reload and re-apply local edits where possible.

## Saga pattern
`ProcessingBanner` polls the document until a terminal status: 1.5 s → 5 s backoff, 60 s cap; after the cap it says so and keeps a background check while the screen is open; a manual refresh is always available; `FAILED` shows the retry/resend action when the backend offers one. Never allow a second submit while processing.

## Idempotency pattern
`IdempotentButton` creates one key per **user intent**, disables while in flight, and reuses the key for retries. Unresolved money postings are stored in the **pending-submission tray** (persisted) with “check status / retry with same key / discard (after verifying)”. A badge on More shows unresolved items.

## Two-currency form section
Currency picker (base/secondary) · `fxRate` (prefilled, editable only if allowed) · base-equivalent total · deviation warning bar.

## Lists
Search bar (debounced 350 ms), filter chips, offset paging, empty/error/forbidden states, pull-to-refresh, skeleton rows; fixed row heights where possible.

## Settings
Language, appearance (System/Light/Dark), app lock timeout, sessions/logout, diagnostics (support code), about/version, update prompt. Numbers have no setting: every formatter uses Latin digits — see [`09`](09-first-run-language-theme-splash.md).
