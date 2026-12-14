# C5.6 — Pilot and rollout runbook

Date: 2026-12-13. Branch `feat/c5-hardening-release`. Task:
[`c5.md`](../tasks/c5.md) C5.6. Design:
[`08-quality-ci-release.md`](../../../platform/docs/design/08-quality-ci-release.md).
Distribution: [ADR-006](../../../platform/docs/adr/006-distribution-and-vendors.md) —
a signed APK from the factory's server, so a "staged rollout" is a sequence of
invited customer waves, not a Play Console percentage. The gates and the
rollback are the same.

## The three waves

| Wave | Audience | Size | Minimum soak | Gate to continue |
|---|---|---|---|---|
| 1 — pilot | Factory staff who order, plus 3–5 friendly shops | 5 % of active customers, at least 5 accounts | 72 h | All gates below green |
| 2 — limited | The rest of the pilot list, excluding anyone who asked to wait | 20 % | 5 days | All gates below green |
| 3 — general | Every active customer | 100 % | — | Post-launch review scheduled |

"Active customer" is the factory's own list, not the app's install count. A
customer enters a wave when the distribution message reaches them; the APK URL
is the same for every wave, so the wave is enforced by *who is told*, not by the
binary. Do not publish the URL on a public page before wave 3.

Each wave starts only after the previous wave's gate has a named approver
(operations lead + engineering lead) and the previous APK and its symbols are
archived.

## Gates

| Gate | Threshold | Source | Fallback while Crashlytics is inert |
|---|---|---|---|
| Crash-free sessions | ≥ 99.5 % | Crashlytics dashboard | Gateway 5xx rate < 0.5 % of requests and no crash report from support |
| Launch success | ≥ 99 % of cold starts reach the shell | Crashlytics "app start" or manual sampling | Support calls about a stuck splash screen |
| Sign-in success | ≥ 95 % of OTP requests end in a session | Gateway logs (`auth.otp.*`) | Same |
| Order creation | ≥ 99 % of submits answer 2xx/4xx (no 5xx) | Gateway logs (`orders.create`) | Same |
| P1 incidents | 0 open | Incident log | — |
| Open P2 defects | ≤ 2, each with an owner | Issue tracker | — |

Crashlytics has no Firebase project yet (ADR-006), so the crash-free line
cannot be measured today. The fallback is weaker: it sees only failures a
customer reports. **This is a known gap, and wave 3 must not start until the
Firebase project exists or the factory accepts the fallback in writing.**

The same applies to the "reviewer can log in" and "suite green in CI nightly"
criteria of C5.4/C5.5: the local journey proves the flow, the nightly workflow
is wired, and staging secrets are still missing (P0.9).

## Distribution message

Send one message per wave, in Arabic (and English where the shop prefers it):

> إصدار جديد من تطبيق بكداش: `<version>`. للتركيب: `<url>`. الجديد: `<notes>`.
> إذا واجهت مشكلة، أرسل رمز الدعم الظاهر في شاشة التشخيص إلى `<support>`.

The message names the version, the URL and what changed. It also asks the
customer to keep the previous version installed until the new one opens, which
is the only rollback a customer can perform without help.

## Feedback channel

- **Support phone/WhatsApp:** `<number>`, staffed on working days.
- **E-mail:** `<support@bkdash.example>`.
- **In-app diagnostics:** the diagnostics screen copies a report with the
  environment, app version, correlation ids and the last error. Ask for it in
  every bug report; it is PII-free by design (C5.3).
- **Triage:** engineering reads the channel daily during waves 1 and 2, then
  weekly. A report is classified P1 (cannot sign in, cannot order, data loss or
  a security issue), P2 (one screen broken, workaround exists), P3 (cosmetic).
  P1 pauses the wave until fixed or rolled back.

## Rollback and hotfix

The update gate cannot force a downgrade, so "rollback" means *stop the bad
build and re-issue the previous code as a higher version*. The procedure:

1. **Halt.** Remove the APK link from the distribution message/page and tell
   the wave to keep or reinstall the previous file. If the build is already on
   `minAppVersion`, lower it only if the previous build can read the contract;
   otherwise the hard-update prompt must point at the fixed build.
2. **Decide.** Data or security damage → immediately; one broken screen with a
   workaround → hotfix in the next normal build, with the wave paused.
3. **Branch.** `hotfix/customer-<version+1>` from the release tag, not from
   `main`. Cherry-pick only the fix. A hotfix does not carry new features.
4. **Build and verify.** CI builds the `prod` flavor, signs it, runs the release
   checklist's smoke section on a device, and confirms the APK installs over
   the previous release (`adb install -r`).
5. **Publish.** New `versionCode`, same URL pattern, a distribution message that
   says "install this to replace `<bad version>`". Archive the bad APK and its
   symbols with an incident note; do not reuse its version code.
6. **Contract safety.** The fixed build must talk to the server the bad build
   talked to. Do not remove or change a field an installed build reads; add a
   new field and keep the old one for one release cycle.
7. **Record.** Incident date, wave, symptom, correlation ids, root cause, the
   fix, the gate that missed it, and the test or check that would catch it.

**Rehearsal:** run steps 3–5 once with a throwaway build before wave 1 —
build the current tag twice with different build numbers, install the second
over the first, confirm the app opens and the session survives, then delete the
throwaway from the server. Record the date and the outcome below. This has not
been rehearsed yet; `0.1.0` is the first build, so there is no previous release
to re-issue. Rehearse at `0.1.1`.

## Rollout log

Fill one row per wave and keep it with the release notes.

| Wave | Date | Version | Accounts told | Sessions | Crash-free | P1/P2 | Decision | Approver |
|---|---|---|---|---|---|---|---|---|
| 1 | | | | | | | | |
| 2 | | | | | | | | |
| 3 | | | | | | | | |

## Post-launch review

One week after wave 3, the operations and engineering leads review:

- the gate table with real numbers, including the crash-free source;
- the top three crashes or support themes, and whether each needs a hotfix;
- the order funnel (opened catalogue → cart → checkout → submitted → confirmed)
  for abandoned steps;
- sign-in failures by cause (expired code, rate limit, blocked account);
- whether `minAppVersion` should move, and whether the previous APK can be
  retired;
- the C5.5 pack: any store answer that changed, and the privacy policy date;
- the next release's scope and date.

The review ends with a written decision: keep the release, hotfix, or pause the
remaining waves. The decision is linked from the rollout log.

## What this runbook does not claim

- No wave has run; there are no sessions, crash-free numbers or approvers yet.
- Crashlytics is not collecting (no Firebase project), so the 99.5 % gate has
  no dashboard behind it.
- No hotfix has been rehearsed, because `0.1.0` is the first build.
- Staging is not deployed (P0.9), so the pilot's backend is the factory's
  production deployment; that deployment and its TLS/backups are outside this
  repository.
