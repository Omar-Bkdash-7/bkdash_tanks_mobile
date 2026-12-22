# 08 — Quality, CI/CD, release

## Test pyramid
| Level | Tooling | Targets |
|---|---|---|
| Unit | `flutter_test`, `mocktail` | `core`, `money`, `auth`, repositories; coverage gate ≥ 95 % (`core`,`money`), ≥ 85 % (`auth`,`api_client` hand-written), ≥ 70 % features (raise over time) |
| Widget | `flutter_test` + `testing` pump helpers | every screen state (loading/empty/error/forbidden/processing) |
| Golden | built-in goldens (evaluate `alchemist` in P1.7) | design-system components and key screens: ar-RTL & en-LTR × light/dark × 1.0/1.3/2.0 text scale |
| Contract | generated client vs committed OpenAPI examples | decode all examples; money stays string; regenerate-and-diff |
| Integration | `integration_test` against **staging** with per-role accounts | critical journeys per app (C5.4, S9.4) |
| Performance | integration timelines | budgets in `07` |
| Accessibility | semantics tests + `tool/check_semantics.dart` + manual TalkBack/VoiceOver | C5.1, S9.3 |

## CI (GitHub Actions)
PR: `dart format --set-exit-code` · `flutter analyze --fatal-infos` · boundary check · accessible-name scan · unit/widget/golden with coverage · regenerate API client and diff · gitleaks · dependency audit (osv-scanner, `dart pub outdated` report) · debug build per app · size report. `main`: integration suite vs staging (nightly + on release branches). Tags `customer-vX.Y.Z` / `staff-vX.Y.Z`: signed release build, symbol upload, distribution lane.

## Branching and commits
Trunk-based; short-lived `feat/<task-id>-slug` branches; conventional commits ending with the task ID (`feat(auth): single-flight refresh (P2.4)`); squash merge; PR template with the Definition of Done.

## Flavors and versions
`dev` / `staging` / `prod` via `--dart-define-from-file`; distinct application ids and icons per flavor (`com.bkdash.customer[.dev|.staging]`, `com.bkdash.staff[…]`). Version = `major.minor.patch+build` (build from CI run number). `minAppVersion` from `/config` drives soft/hard update prompts.

## Release
Android: signed AAB/APK (keystore in CI secrets), R8/obfuscation (`--obfuscate --split-debug-info`), staged rollout 5 % → 20 % → 100 % with crash-free gate ≥ 99.5 %. iOS: automatic or manual signing as accounts allow. Distribution channel per ADR-006 (store, internal track, Firebase App Distribution, MDM or signed-APK server). Rollback = halt rollout + hotfix branch + `minAppVersion` guard.

## Store compliance checklist (customer app especially)
Privacy policy URL · data-safety/privacy-nutrition form (email, phone, name, order history) · **in-app account deletion** (P0.8/C4.4) · test credentials and reviewer notes (OTP path for reviewers!) · age rating · permission rationales (camera only in staff app) · ar/en listing and screenshots.

## Dependency hygiene
Pin exact versions in lockfiles; weekly Dependabot (pub, Actions, Gradle); major upgrades only via their own task + ADR; no package added without ADR when it adds a native plugin or > 100 KB.
