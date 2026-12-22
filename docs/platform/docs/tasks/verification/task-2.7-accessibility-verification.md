# Task 2.7 — Accessibility coverage (Low–Medium): verification log

Date: 2026-12-22. Branch: `feat/frontend-cold-start-critical-path`.

Scope: the design-system golden matrix, a source-level accessible-name audit,
and semantics tests for the custom document widgets. Material supplies most
labels; the custom widgets that compose their own reading order were the risk
area.

## What changed

### 2.0× golden matrix

- `packages/design_system/test/golden_test.dart` now runs `ar`/`en` × light/dark
  × text scale **1.0 / 1.3 / 2.0** (6 sheets → 72 images total). `_Heights` has
  a measured 2.0 tier.
- **24 new goldens** (`*_2.0.png`, 6 sheets × 2 locales × 2 brightness). The 48
  existing 1.0/1.3 PNGs are byte-identical.
- Measuring at 2.0 found one overflow: the overview sheet's Arabic/dark hero
  card overflowed its amount row by 95 px to the right. The hero amount is now
  in a `Flexible` + `FittedBox(fit: BoxFit.scaleDown)` so the display figure
  stays one line inside the card. All 24 2.0 combinations then rendered without
  an exception.

### Semantics

- `packages/design_system/lib/src/document/line_editor.dart`: total row merges
  label + amount; inline line error is a live region; item-picker heading is a
  header and its no-results message is live.
- `packages/design_system/lib/src/document/pending_submissions_tray.dart`:
  status icon is one labelled live node (verified / awaiting verification /
  checking state); title + subtitle and created + key merge; checking spinner
  has a label.
- `packages/design_system/lib/src/widgets/processing_banner.dart`: the banner
  is a live region and its progress indicator is labelled.
- `packages/design_system/lib/src/widgets/paged_list.dart`: loading-more footer
  is one named live region; footer error is live.
- `packages/design_system/lib/src/widgets/states.dart`: skeleton list is one
  named live placeholder; stale-data progress bar is labelled.
- `packages/design_system/lib/src/widgets/splash.dart`: progress bar is labelled
  with the splash label.
- `packages/design_system/lib/src/widgets/status.dart`: timeline dots carry the
  done/current/pending state word and each row merges into one reading unit.
- `packages/design_system/lib/src/widgets/surfaces.dart`: key-value rows merge
  when there is no trailing control; a trailing action keeps its own node.
- `packages/design_system/lib/src/document/document_scaffold.dart`: lines and
  totals headings are headers, totals rows merge, and a disabled action bar is
  one disabled named node instead of silent live buttons.
- App progress indicators and icon buttons were given localized labels /
  tooltips (23 progress indicators and all 65 icon buttons are now covered by
  the scan). `apps/customer/lib/features/account_gate/presentation/gate_screen.dart`
  plus staff pickers, forms and sales screens.
- Seven ARB keys added to both `packages/l10n/lib/l10n/app_ar.arb` and
  `app_en.arb` (and generated localizations): `document_actionsDisabled`,
  `document_timelineDone`, `document_timelineCurrent`,
  `document_timelinePending`, `document_pendingVerified`,
  `document_pendingUnverified`, `document_pendingChecking`.

### Tests and guard

- `packages/design_system/test/accessibility_semantics_test.dart`: **17 tests**
  over the semantics tree for line editor, pending tray, processing banner,
  paged-list footer, document scaffold, timeline, key-value row, async states,
  skeleton list and splash.
- `tool/check_semantics.dart`: source scan (comment/string/interpolation aware)
  that requires `semanticsLabel:` on every `CircularProgressIndicator` /
  `LinearProgressIndicator` and `tooltip:` on every `IconButton` in
  `apps/customer`, `apps/staff` and `packages/design_system` (`lib/`). Current
  result: **23 progress indicators labelled, 65 icon buttons named across 489
  files**.
- Wired into `.github/workflows/ci.yml` (after the observability check) and
  listed in `tool/ci_check.dart`.

### Docs

- `docs/platform/docs/design/06-design-system.md`: golden matrix
  `1.0/1.3/2.0`, live-region / semantics coverage and the accessible-name scan.
- `docs/platform/docs/design/08-quality-ci-release.md`: 2.0 scale in the golden
  row and semantics check in the accessibility row and PR gate list.

## Gates actually run (Linux, `--no-pub`)

| Gate | Command | Result |
|---|---|---|
| format | `dart format --output=none --set-exit-if-changed <changed files>` | clean (31 files) |
| audit | `dart run tool/check_semantics.dart` | pass: 23 progress, 65 icon buttons, 489 files |
| CI wiring | `dart run tool/ci_check.dart` | pass: 5 workflows |
| boundaries | `dart run tool/check_boundaries.dart` | pass: 11 packages |
| no floats | `dart run tool/check_no_double.dart` | pass |
| PII logs | `dart run tool/check_pii_logs.dart` | pass |
| design-system tests | `flutter test` in `packages/design_system` | **252 passed** (17 semantics, 72 golden images) |
| staff tests | `flutter test` in `apps/staff` | **890 passed** |
| customer tests | `flutter test` in `apps/customer` | 332 passed, 1 skipped; all 34 committed golden comparisons mismatched locally (see below) |
| l10n tests | `flutter test` in `packages/l10n` | **50 passed** |
| design-system analyze | `flutter analyze --no-pub --fatal-infos` in `packages/design_system` | No issues found |
| l10n analyze | `flutter analyze --no-pub --fatal-infos` in `packages/l10n` | No issues found |
| staff analyze | `flutter analyze --no-pub --fatal-infos lib` (local-filesystem copy, see note) | No issues found |
| customer analyze | `flutter analyze --no-pub --fatal-infos lib` (local-filesystem copy, see note) | No issues found |
| observability / Firebase | `dart run tool/check_observability.dart`, `tool/check_google_services.dart --app customer/staff` | pass |

Note: the full workspace lives on a WSL 9p mount where `flutter analyze` on
the apps stalled for >14 minutes without emitting results. The apps `lib/`
trees were copied to `/tmp` with the workspace package config and analyzed
there; no Dart files changed after that copy.

## Not verified here

- **Manual TalkBack / VoiceOver** on a physical Android/iOS device — not
  available in this environment. The semantics tree assertions and source scan
  are the local evidence.
- **Customer app golden comparisons:** the full customer suite passed 332
  tests and skipped 1, while all 34 committed customer goldens reported pixel
  differences on this local WSL/9p Linux setup (the repo notes customer
  goldens are only reproducible on the CI Linux rasterizer). No customer golden
  bytes were changed; this is treated as an environment/rasterizer mismatch and
  must be confirmed by CI. The only customer source edit is a `semanticsLabel`
  on a progress indicator (no painting change), and all design-system goldens
  pass byte-identically.
- **Staging / nightly CI / signed builds / device tests** — not run locally.
