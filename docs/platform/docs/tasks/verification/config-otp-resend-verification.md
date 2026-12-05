# `/v1/config` — the OTP resend interval: verification log

Date: 2026-12-03, rebased and re-pinned 2026-12-05. Contract re-synced at
backend `28a350c`, the squash merge of backend PR #50 (P0.1 idempotency):
`contractVersion` `1.0.0`, **151 operations, 150 error codes, 26
permissions**.

## Why

`design/04` step 2 says the resend cooldown comes from `GET /v1/config`, but
the `auth` object carried `accessTokenTtlSeconds` only. P2.4 used a constant
60 s and listed the gap: a deployment that set 120 told the user "resend now"
while auth still answered 429, and one that set 30 made the user wait twice as
long as the server requires.

## What

| Piece | Change |
|---|---|
| `contracts/openapi.json` + `contract.lock.json` | re-synced with `dart run tool/sync_contract.dart`; the only schema change is `auth.otpResendIntervalSeconds` and its `required` entry, and the lock records the backend commit |
| `SystemConfig` | the field is parsed at path `auth`; an absent one is a gateway **older than the field** (its auth enforced the 60 s default), a named fallback rather than a silent guess |
| `OtpResendCooldown` | `interval` is required, and `of(config)` reads `auth.otpResendIntervalSeconds`; the `backendDefault` constant is gone, so no second default exists in the client |
| `design/04` (step 2) | the cooldown is the deployment's value, not a constant |
| `p2.md` / `p2.4-verification` | the gap is recorded as closed, with the backend PR |

## Gates

| Gate | Command | Result |
|---|---|---|
| format | `dart format --output=none --set-exit-if-changed .` | clean |
| analyze | `flutter analyze --fatal-infos` | No issues found |
| contract | `dart run tool/check_contract.dart` | pass (the lock matches the pinned files) |
| tests (api_client) | `flutter test` in `packages/api_client` | **14 passed** (the body now carries the field, and a body without it is refused) |
| tests (auth) | `flutter test` in `packages/auth` | **56 passed** (one new: a deployment of 30 s shows 30 s) |
| boundaries | `dart run tool/check_boundaries.dart` | pass, 11 packages |

## Decisions

1. **The value is the published one, and absence has one meaning.** A
   constant here was the bug: the number it counts must be the number the
   server enforces. The field is optional in the contract (a new required
   response property is a breaking change — the backend's `contract-diff`
   refused the first attempt, and ADR-084 made the same trade for
   `Idempotency-Key`), so absence is defined as a gateway older than the
   field, whose auth enforced 60 s.
2. **The constructor takes the interval, and `of(config)` is the only way the
   app builds it.** The cooldown stays testable with a plain `Duration`
   (30 s and 120 s deployments are two values, not two code paths).
3. **The contract version does not move.** The backend change is additive and
   the pinned lock records the commit; the client regenerates with it in this
   PR, so no version bump is needed on either side.

## The rebase onto `main` (2026-12-05)

This branch was based on `feat/p2.4-auth-session` (PR #22), which merged as
`c5cc109`. Its one commit was re-applied on `main`, and its earlier
base commit (`feat(shared): one presentation policy…`) was dropped — that work
had already merged as PR #24.

The pinned bundle was then re-synced from the backend rather than resolved by
hand, so the branch carries the current contract instead of a merge of two
older ones: 144 → **151 operations** (P0.3's rate routes and P0.1's header
parameters), 150 error codes, 153 → 151 named schemas (two unreachable health
components pruned), 26 permissions. Everything in this record that mentions a
count is the new one; the change here is still only
`auth.otpResendIntervalSeconds`.

## Not verified

- **No live gateway answered `/v1/config`**: the parser is tested against the
  contract's body shape, and the backend runs its own `openapi:generate`; the
  compose and kind stacks were not started here.
- **No screen shows the countdown yet**: C0.1/S0.1 own the login screen, so
  the value is read and tested, and nothing renders it.
