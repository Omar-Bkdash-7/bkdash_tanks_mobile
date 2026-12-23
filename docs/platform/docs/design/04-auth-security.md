# 04 — Authentication, sessions and security

## Session state machine
`unknown` (cold start, restoring) → `unauthenticated` | `authenticated(claims)` → (`expired` → refresh → authenticated | unauthenticated). Customer-only account gates (`preparing`, `pending`, `blocked`) sit **after** authentication (customer app design).

## OTP login
1. `POST /auth/otp/request {email}` → neutral response (no account enumeration).
2. UI starts a resend cooldown with `auth.otpResendIntervalSeconds` from `GET /v1/config` — the number auth itself enforces, never a constant of its own — persisted so a restart does not reset it.
3. `POST /auth/otp/verify {email, code}` → token pair. Show remaining attempts / lockout from error codes; 429 shows `Retry-After`.
4. Code input: numeric keypad, `AutofillHints.oneTimeCode`, paste support, auto-submit at full length, no logging of the code.

## Token handling
- Store `{access, refresh}` as one record in `flutter_secure_storage` (Keychain / Keystore-backed). Write is atomic; never split across keys.
- **Single-flight refresh**: all 401s and the proactive refresh checks (a request about to use a token inside the exp − 60 s skew, and app resume) await one shared `Future`. There is no background timer: a suspended app does not run one, so refresh runs on resume and before any request uses a token inside the window — after a long background pause the first request waits on the same shared refresh instead of failing with a 401. The new pair is **persisted before** waiting requests are released (rotation makes the old refresh token worthless).
- **One session lineage**: store writes and state publishes (refresh, claims update, sign-in, sign-out) go through one serialized queue. A refresh result is applied only while the session it started from is still current, so a slow refresh cannot resurrect a logged-out session, overwrite a new login, or pair stale claims with the pre-rotation refresh token.
- Retry the original request once after a successful refresh; never loop.
- Refresh outcomes: success → continue; network error → keep session, surface offline state; `invalid/reused/revoked` → wipe storage, clear caches, route to login with an explanatory message.
- Only the main isolate refreshes (background handlers must not rotate tokens).
- **No browser tabs in v1**: both apps are Android-only (design/01), one app process with one UI isolate, and every repository shares the app's single `SessionController`. Background isolates (`compute` transforms, push handlers) never read the session or call refresh. Customer and staff apps are separate application IDs and sign-ins, and two devices own separate refresh families.
- **If web/desktop is ever added**, cross-tab coordination is a prerequisite: take a Web Lock (or equivalent storage lock) keyed by environment, re-read the persisted pair inside the lock, refresh once, persist, and broadcast the rotation (for example over `BroadcastChannel`) before releasing. In-process single-flight does not coordinate browser tabs.
- Logout: call `POST /auth/logout`, then wipe secure storage, Drift caches, carts and in-memory providers even if the call fails.
- `sid` revoked elsewhere → next 401 ends in clean logout.

## Staff-app device hardening
| Control | Decision |
|---|---|
| App lock | Biometric / device credential (`local_auth`) on cold start and after N minutes in background (default 2, configurable); falling back to re-login after repeated failures |
| Inactivity | Auto-lock after 10 min foreground inactivity (configurable) |
| Screen privacy | Blur in app switcher (iOS); `FLAG_SECURE` via a small platform channel on payroll, payments and statements (Android) |
| Clipboard | Never auto-copy tokens/ids; masked fields for sensitive values |
| Root/jailbreak | Informational warning only (cannot be relied on) |
| Certificate pinning | Decision in ADR-006 (SPKI pin + backup pin, or off); never ship a single pin without rotation plan |

## Data protection
Minimise PII on device: no passwords exist; cache only what screens need; encrypt or skip PII fields in Drift (ADR-005); purge on logout; exclude app data from OS backup (`allowBackup=false`, `NSURLIsExcludedFromBackupKey`). Logs and crash breadcrumbs are redacted (tokens, OTP, e-mails, phones, amounts of payments optional).

## Threat model (mobile, STRIDE-lite)
| Threat | Mitigation |
|---|---|
| Stolen device | App lock, short access TTL, remote revoke via `sid`, secure storage |
| Token theft from backups/logs | Backup disabled, redacted logs, no tokens in crash reports |
| MITM on hostile Wi-Fi | TLS only, no cleartext, pinning per ADR-006 |
| Client-side tampering (prices/totals) | Server is authoritative; app sends only whitelisted fields (P0.5) |
| Replay/double posting | Idempotency keys, pending-submission tray |
| Reverse engineering | `--obfuscate`, no secrets in binary, minimal client logic |
| Privilege confusion | UI gating from claims + server 403 handling; refresh `/auth/me` after 403 |
| Deep-link abuse | Validate and authenticate target before navigating |

## MASVS-lite checklist (used in C5.3 / S9.3)
Storage (no secrets in prefs/logs, backup off) · Crypto (platform keystore only) · Auth (OTP limits respected, session expiry) · Network (TLS, pinning decision) · Platform (deep links, WebViews none, permissions minimal: camera only for scanning) · Code (obfuscation, no debug flags in release, dependency audit clean) · Resilience (root warning, screenshot policy).
