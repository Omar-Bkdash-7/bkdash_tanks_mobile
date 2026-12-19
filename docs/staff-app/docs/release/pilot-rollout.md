# S9.5 — Staff app pilot and rollout runbook

Date: 2026-12-17. Branch `feat/staff-s9`. Task:
[`s9.md`](../tasks/s9.md) S9.5. Design:
[`08-quality-ci-release.md`](../../../platform/docs/design/08-quality-ci-release.md).
Distribution: [ADR-006](../../../platform/docs/adr/006-distribution-and-vendors.md)
— a signed APK from the factory's own server. The release workflow is
[`.github/workflows/release.yml`](../../../../.github/workflows/release.yml).

Related documents:

- Arabic training notes by role: [`training-notes-ar.md`](training-notes-ar.md)
- Support runbook (find a request by support code): [`support-runbook.md`](support-runbook.md)
- Platform release checklist: [`release-checklist.md`](../../../platform/docs/release/release-checklist.md)
- Signing setup: [`android-signing.md`](../../../platform/docs/release/android-signing.md)

## 1. Distribution

The staff app ships as a signed **prod** APK. It is not distributed through
Google Play (ADR-006).

| Item | Value |
|---|---|
| App id (prod) | `com.bkdash.tanks.staff` |
| App ids (side-by-side) | `...staff.dev`, `...staff.staging` |
| Release tag | `staff-vX.Y.Z` |
| Workflow | **Release**, or push the tag |
| Build | `flutter build apk --release --flavor prod --dart-define-from-file=../../config/prod.json --obfuscate --split-debug-info=../../build/symbols/staff` |
| Artifact | `app-prod-release.apk`, size report, split debug symbols |
| Server path | `<DISTRIBUTION_URL>/staff/<version>/bkdash-staff-<version>.apk` |
| Secrets | `KEYSTORE_*`, `GOOGLE_SERVICES_JSON_STAFF`, optional `DISTRIBUTION_URL`/`DISTRIBUTION_TOKEN`, `FIREBASE_TOKEN`, `CRASHLYTICS_APP_ID_STAFF` |

The workflow verifies the APK is signed with `CN=Bkdash` before publishing and
refuses to upload otherwise. If `DISTRIBUTION_URL` is not set, the APK stays as
a workflow artifact and is not served to staff.

Before the first pilot wave, confirm:

- [ ] `config/prod.json` points at the real production gateway (the committed
      `https://api.bkdash.example` is a placeholder).
- [ ] The factory APK server holds the current and previous staff APK and both
      symbol sets.
- [ ] `DISTRIBUTION_URL` and `DISTRIBUTION_TOKEN` are set (or the server process
      is documented and tested by hand).
- [ ] The release checklist's smoke section passed on a real device in Arabic
      and English, including sign-in, app lock, and diagnostics export.
- [ ] The Android package is installed from the server link, not from a local
      debug build. Debug builds use a different app id and must not be used by
      pilot staff.

## 2. Pilot waves

The staff population is known, so the "staged rollout 5 % → 20 % → 100 %" of
design/08 is a sequence of invited staff groups. The APK URL is the same for
every wave; the wave is enforced by **who receives the link**. Do not post the
link on a public page.

| Wave | Audience | Size | Minimum soak | Gate to continue |
|---|---|---|---|---|
| 1 — pilot | Owner/admin plus at least one nominated user for sales, warehouse, production, HR/payroll and finance | 5 % of active staff, at least 5 users (one per role where the role exists) | 72 h | All gates below green |
| 2 — limited | The next group of staff, one more user per role when possible | 20 % of active staff | 5 days | All gates below green |
| 3 — general | Every active staff user | 100 % | — | Post-launch review scheduled |

Each wave starts only after the previous wave's gate has a named approver
(operations lead + engineering lead) and the previous APK and symbols are
archived. During the pilot, keep the previous good APK link available to staff
so they can reinstall it if needed.

## 3. Gates

| Gate | Threshold | Source | Fallback while Crashlytics is inert |
|---|---|---|---|
| Crash-free sessions | ≥ 99.5 % | Crashlytics dashboard | Gateway 5xx rate < 0.5 % of requests and no crash report from support |
| Launch success | ≥ 99 % of cold starts reach sign-in or home | Crashlytics app-start or manual sampling | Support reports of a stuck splash screen |
| Sign-in success | ≥ 95 % of OTP requests end in a session | Gateway and auth logs (`auth.otp.*`) | Same |
| Core writes | ≥ 99 % of submits answer 2xx/4xx, not 5xx | Gateway logs for invoices, payments, stocktake, payroll and production | Same |
| P1 incidents | 0 open | Incident log | — |
| Open P2 defects | ≤ 2, each with an owner | Issue tracker | — |

**Crashlytics gap:** there is no Firebase project yet, so the crash-free gate
cannot be measured from Crashlytics today. The fallback is weaker because it
only sees failures someone reports. **Wave 3 must not start until the Firebase
project exists with `CRASHLYTICS_APP_ID_STAFF` and symbol upload working, or the
factory accepts the fallback in writing.**

The staff suites in S9.4 are still pending their first staging/nightly run. A
pilot wave needs a green nightly run or a signed manual smoke on staging first.

## 4. Distribution message

Send one message per wave. Arabic is the default; add English for staff who
prefer it. Use the factory's real support contact and URL.

> إصدار جديد من تطبيق بكداش للموظفين: `<version>`.
> للتركيب: `<url>`.
> الجديد: `<notes>`.
> احتفظ بالإصدار السابق حتى تتأكد أن الجديد يفتح ويعمل.
> إذا واجهت مشكلة، أرسل رمز الدعم الظاهر في شاشة تشخيص التطبيق إلى `<support>`.

The message must name the version, the URL and what changed. For a pilot wave,
also name the role group invited.

## 5. Pilot feedback

- **Support channel:** `<support phone/WhatsApp>` and `<support e-mail>`,
  staffed on working days during pilot waves.
- **What to collect:** role, app version and build (from diagnostics), steps,
  expected and actual result, time of the problem, and the support codes.
- **Screenshots:** payroll, payment and statement screens are protected by
  `FLAG_SECURE`, so screenshots may be blank or blocked. Ask for the
  diagnostics text instead. Do not ask for OTPs, tokens or salary/payment
  values in chat.
- **Triage:** engineering reads the channel daily during waves 1 and 2, then
  weekly. Classify each report as P1 (cannot sign in, cannot post a payment or
  payroll, data loss, security issue), P2 (one screen or one workflow broken,
  workaround exists) or P3 (cosmetic). A P1 pauses the wave immediately.
- **Where it goes:** record each report in the feedback log with its decision.
  Engineering follows [`support-runbook.md`](support-runbook.md) to find the
  request by its support code.

## 6. Rollback and hotfix

The update gate reads `minAppVersion` and cannot force Android to downgrade a
newer version code. "Rollback" therefore means **stop handing out the bad build
and publish the previous good code as a higher version**. The previous good
APK can also be installed over the bad one only when its version code is
higher; otherwise reinstall requires clearing the app or using the next fixed
build.

### Procedure

1. **Halt.** Remove the bad link from the distribution message/page and tell
   the wave to stop installing it and to keep the previous APK. Check
   `minAppVersion`: lower it only if the previous build can still read the
   current contract. If the bad build is already mandatory, point the
   hard-update prompt at the fixed build.
2. **Decide.** Data corruption, payment/payroll error, security issue or
   sign-in outage → pause the wave and fix immediately. One broken screen with
   a workaround → pause the wave and ship a hotfix in the next normal build.
3. **Branch.** Create `hotfix/staff-<next-version>` from the **release tag**
   `staff-v<bad-version>`, not from `main`. Cherry-pick only the fix. A hotfix
   carries no new features.
4. **Build and verify.** Tag the hotfix `staff-v<next-version>` so the Release
   workflow builds `prod` with the upload key and `CN=Bkdash` check. Run the
   release checklist smoke on a device in Arabic and English, including OTP
   sign-in, app lock, diagnostics, and one state-changing write per affected
   role. Confirm `adb install -r` works over the previous install.
5. **Publish.** The version must be higher than the bad build and use a new
   CI build number. Upload under the same server pattern, then send a new
   distribution message: "install this to replace `<bad version>`". Archive
   the bad APK, its symbols and an incident note. Never reuse the bad version
   or build number.
6. **Contract safety.** The fixed build must talk to the same server the bad
   build talked to. Do not remove or change a field an installed build reads.
   Add a new optional field and keep the old one for one release cycle.
7. **Record.** Date, wave, version/build, affected roles, symptom, support
   codes, root cause, fix, the gate that missed it, and the test or check that
   will catch it next time.

### Rehearsal

Before wave 1, rehearse steps 3–5 once with a throwaway build:

1. Build the candidate tag with two different build numbers.
2. Install the first on a device, sign in, then install the second over it
   with `adb install -r`.
3. Confirm the second build opens, the session or re-login works, and a core
   action succeeds.
4. Delete the throwaway from the APK server and record the date and result
   below.

Rehearsal status: **not performed yet.** This repository has no release tag,
production APK server credentials or attached device in this pass. Record the
rehearsal result here before wave 1.

| Date | From version | To version | Device | Result | Performed by |
|---|---|---|---|---|---|
| | | | | | |

## 7. Rollout log

Fill one row per wave and keep it with the release notes.

| Wave | Date | Version/build | Staff told | Active sessions | Crash-free | P1/P2 | Decision | Approver |
|---|---|---|---|---|---|---|---|---|
| 1 | | | | | | | | |
| 2 | | | | | | | | |
| 3 | | | | | | | | |

## 8. Post-launch review

One week after wave 3, the operations and engineering leads review:

- the gate table with real numbers, including the crash-free source;
- the top three crashes or support themes and whether each needs a hotfix;
- sign-in failures by cause (expired code, rate limit, suspended account);
- failed writes or stuck confirmations by role (invoice, stocktake, run,
  payroll) using support codes;
- whether `minAppVersion` should move and whether the previous APK can be
  retired;
- the training notes and whether any role needs a refresher;
- the next release scope and date.

Record the written decision: keep the release, hotfix, or pause remaining
waves.

## What this runbook does not claim

- No pilot wave has run. There is no pilot feedback, rollout log entry or
  approver yet.
- Crashlytics is not collecting, so the 99.5 % crash-free gate has no dashboard
  behind it.
- No staff hotfix or rollback has been rehearsed: no `staff-v*` release tag
  exists here and no production APK server credentials or device are
  available in this pass.
- `config/prod.json` still has the example API host, and the production server
  is outside this repository.
