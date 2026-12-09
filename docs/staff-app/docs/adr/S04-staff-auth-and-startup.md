# ADR S04 — Staff sign-in, role gate and startup order

**Status:** Accepted (2026-12-09), by S0.1.
**Date:** 2026-12-09.
**Evidence:** [`design/02`](../design/02-navigation-permissions.md),
[`design/09`](../design/09-first-run-language-theme-splash.md),
[`verification/s0.1-verification.md`](../tasks/verification/s0.1-verification.md),
and `apps/staff/test/features/auth/`, `apps/staff/test/features/startup/`.

## Context

The staff app shares the platform's identity and auth service with the customer
app, but its audience is different. Staff accounts are provisioned by an
administrator; there is no self-registration and no password to manage. The
customer app already owns registration, passwordless email OTP and the
account-state gate, and the staff build must not duplicate them.

Two other facts shape startup. First, a valid session is not the same as the
right audience: any email can request a code at the shared endpoint, and the
account behind it may be a customer. Second, the first frame depends on several
independent answers: the device preferences, the deployment configuration, the
minimum supported version, the restored session and the server's current
permissions. Their order is a security and behaviour decision, not an
implementation detail.

## Decision

1. **Email OTP only.** The staff app has no registration form, no password and
   no "create account" path. Sign-in is the shared email-OTP flow: request a
   code only when the persisted wait for that address has elapsed, verify it,
   and store the pair before the router moves. The resend interval comes from
   `GET /v1/config`, never from an app constant; an optional published code
   length drives auto-submit, otherwise the button submits.
2. **The role gate comes after the token.** A valid session whose role does not
   use the staff app is sent to the staff-only explanation with a sign-out
   action. It is not a login error, not a silent logout and not a shell with
   customer modules hidden. A customer token that happens to carry a listed
   staff permission still never enters the staff registry.
3. **Bootstrap order is fixed.** Load the device preferences first (so the
   first screen is already in the right language and theme), then
   `GET /v1/config`, then the hard update floor, then session restore, then
   `GET /auth/me` for a staff session. Below a hard floor no refresh token is
   spent and no `/auth/me` is read: there is no reachable screen for the result.
   A config failure is a startup error with a retry, not a fall-through to
   login.
4. **`/auth/me` is authoritative for claims.** The token's claims are a snapshot
   of issue time. Bootstrap, resume, a 403 and the not-allowed Retry call
   `GET /auth/me` and adopt the returned permissions without rotating the token
   pair (`SessionController.applyClaims`). A failed read keeps the token's
   claims and logs; the server still refuses every action, so a stale menu is a
   smaller problem than an empty one.
5. **One pure redirect table.** `redirectFor` maps
   `(stage, location, intended, carried, permissions)` to a destination. The
   stages are booting, startup failed, hard update, onboarding, signed out,
   wrong role and active. The router only supplies the current stage; it does
   not own navigation logic. This makes the whole startup and session map
   testable without a network or a widget.
6. **Deep links are carried, not trusted.** Only signed-in shell routes become
   a `from` target. Auth screens, explanation screens, absolute URLs,
   scheme-relative URLs and unknown paths are refused. A target survives login
   and onboarding and is re-checked against the claims before it opens.
7. **Onboarding is a signed-out first run only.** A restored session never sees
   it: the keystore proves a prior run, and preferences may have been cleared
   without the session being cleared. The preference record is the C1.6 schema,
   so a future shared package needs no migration.
8. **Sign-out cleans the device.** The server revoke is best effort; the local
   secure session wipe is not. The remembered address and the OTP cooldown are
   cleared too, so the next person on a shared phone starts from a clean form.

## Consequences

- One auth stack and one set of endpoints serve both apps; the staff app adds
  only presentation, the role gate and its first-run screens.
- The startup path has one explanation screen per failure and one retry; a
  config outage cannot look like a wrong password.
- The hard update floor is evaluated before the session, so a blocked build
  does not consume a refresh family or reveal a shell it cannot use.
- A permission change reaches the device on resume or after a 403 without a
  restart, but not instantly; a stale tab can remain until one of those events.
- The redirect table and the `from` allow-list are the security boundary for
  deep links; a new route must be added to the known/intended sets deliberately.
- Onboarding and preferences are local: clearing app data can show onboarding
  again while the session survives, which is why the restored-session rule
  exists.
- The staff build can share an auth package but must keep its own audience
  check; the server does not know which app the token was issued to.

## Alternatives considered

- **A separate staff identity or password store.** Rejected: more secrets to
  manage, and the backend already supports the shared OTP endpoints.
- **Reuse the customer registration gate.** Rejected: staff accounts are
  provisioned; a self-registered customer must not become staff.
- **Treat a customer session as a login failure.** Rejected: the token is valid,
  so "wrong audience" is a distinct explanation with a sign-out, not an auth
  error the person can retry.
- **Read `/auth/me` before the update gate.** Rejected: a build below the floor
  cannot use the answer, and the read spends a token refresh for nothing.
- **Infer the stage in each widget.** Rejected: the same conditions would be
  recomputed and diverge; a pure table is one testable answer.
- **Let the server decide the first screen.** Rejected: the first frame must
  render offline from local preferences and the stored session; the server is
  authoritative for permissions, not for app navigation.
