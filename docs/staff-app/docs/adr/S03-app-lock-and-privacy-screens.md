# ADR S03 — App lock and privacy screens

**Status:** Accepted (2026-12-09), by S0.3, with the iOS app-switcher blur
deferred: this repository has no `ios/` project.
**Date:** 2026-12-09.
**Evidence:** [`design/04`](../../../platform/docs/design/04-auth-security.md),
[`verification/s0.3-verification.md`](../tasks/verification/s0.3-verification.md),
and `apps/staff/test/features/app_lock/`, `apps/staff/test/features/privacy/`.

## Context

Staff phones carry payroll, payment and statement screens and are often shared,
left unattended or lost. A signed-in session must not stay readable just because
the app is already open. Android also puts the last frame in the app switcher
and permits screenshots unless the window opts out; a screenshot of a payroll
screen is a data leak that no server permission can prevent.

The app already has a secure session store and a session state machine. What it
adds here is a local gate in front of a valid session, and a screen-level
privacy policy. There is no app-specific password to provision, and an iOS
project does not exist yet, so the iOS blur cannot be implemented from this
tree.

## Decision

1. **The device credential is the lock.** The app delegates to the system
   biometric/PIN/pattern prompt through `local_auth` (`biometricOnly: false`).
   It does not add an app PIN or a second secret. A device with no credential is
   let through with a warning instead of being trapped behind a cover it can
   never open.
2. **Three triggers, one cover.** The full-screen cover appears on:
   - a cold start with a restored staff session;
   - a resume after the configured background stay (default 2 minutes);
   - a foreground left untouched for the configured inactivity time (default
     10 minutes).
   Both delays are settings, persisted with the other preferences, and default
   to design/04's values. A successful prompt unlocks and restarts the idle
   clock.
3. **An interactive sign-in is already authentication.** An OTP sign-in does not
   immediately ask for the device credential. Only a session restored from the
   keystore is the cold-start case. A customer session is not a staff session to
   protect and never gets the cover.
4. **The cover is a stack layer above the navigator.** It covers dialogs as
   well as screens, `PopScope` prevents back navigation, and the shell stays
   mounted but is not readable or tappable. It prompts once when it appears;
   cancel leaves a deliberate retry.
5. **Refusals are bounded.** Three failed prompts end the session and clear it.
   The cover stays up until the local wipe completes, so the shell cannot flash
   the content the person just failed to unlock. Cancel is not a failed attempt.
   An explicit Sign out on the cover is always available.
6. **A remote revocation wins.** When a refresh is refused, the cover is removed
   and the router lands on login with the session-lost notice. The lock never
   keeps a dead session behind it. The lock's fallback uses the same sign-out
   provider as the buttons, so the last address and OTP wait are cleared too.
7. **Sensitive screens set `FLAG_SECURE` on Android.** A reference-counted
   `SensitiveScreen` requests the flag through the minimal
   `com.bkdash.tanks.staff/privacy` method channel: the first sensitive screen
   turns it on, the last one turns it off. Payroll, payments and statements use
   it; the HR, Finance and Admin placeholders carry it until the real screens
   replace them. Losing the flag (a missing plugin or a platform error) must not
   take a financial screen down.
8. **The flag is released by the last screen.** The platform flag is per window,
   not per route, so a payment screen pushed over a statement cannot clear it by
   disposing. `ScreenPrivacyController` owns the count.

## Consequences

- The lock adds friction that is configurable; the defaults are short enough
  for payroll and finance and long enough not to interrupt normal selling.
- Security is only as strong as the device credential. A phone with no secure
  lock screen is not protected by the app lock; the app chooses availability
  over an unopenable cover and logs the skip.
- The device prompt, a real wrong PIN and a process kill/relaunch still need an
  on-device check; the widget tests use a fake authenticator.
- The Android screenshot block is native and also needs a device check. iOS
  app-switcher blur remains open until an `ios/` project exists; Android's
  `FLAG_SECURE` also removes the app-switcher preview on platforms that honour
  it.
- Every future sensitive screen must remember `SensitiveScreen`; the rule is
  recorded in the conventions and cannot be enforced by the type system alone.
- The cover is not a route, so a deep link cannot navigate around it; it is
  removed only by a successful prompt, a sign-out, a disabled preference or a
  session loss.

## Alternatives considered

- **No lock.** Rejected: a shared or lost phone with a live session exposes
  payroll and payments.
- **An app-specific PIN.** Rejected: another secret to provision, reset and
  leak, with no security gain over the device credential.
- **An unmaintained screenshot plugin.** Rejected: the requirement is one window
  flag; a small first-party channel is less risk than an abandoned dependency.
- **Lock on every resume regardless of time.** Rejected: it makes normal
  multitasking painful; design/04 asks for a configurable delay.
- **Native iOS blur now.** Deferred: the repository has no `ios/` project, so
  there is nothing to build or test. It stays an explicit open item rather than
  a claimed implementation.
- **Fail locked when no credential exists.** Rejected: it creates a loop the
  user can never leave; letting the session through with a warning is the only
  usable fallback.
