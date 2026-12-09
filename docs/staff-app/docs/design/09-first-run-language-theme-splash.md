# 09 — First run: language, theme, splash and illustrations

**Status:** decided with customer C1.6 (2026-12-08); adopted by the staff app
(2026-12-09): preferences, splash, onboarding, settings, email-OTP sign-in and
the permission-driven shell. Staff screen goldens and the iOS privacy blur
remain open.
**Source of truth for the customer app:** `apps/customer/lib/features/preferences/`
and `apps/customer/test/first_run_test.dart`. **Shared widgets/assets:**
`packages/design_system` and `packages/l10n`.

The staff app loads the same preference record behind `BkdSplashScreen`, shows
staff-specific onboarding once, signs in with the shared email-OTP flow and runs
the permission-driven shell. Language, appearance and app-lock settings are
reached from Home and More. The shared auth illustrations are in use; the staff
screens do not have golden bytes yet.

## Decisions

| Area | Decision |
|---|---|
| Initial language | The device language, narrowed to `ar`/`en` (Arabic for an Arabic device, English otherwise). No language question on first launch. |
| Changing language | A settings section ("Language and appearance"), applied immediately and persisted. |
| Numbers | Always Latin digits `0-9`, in every language. There is **no** digit setting and no Eastern Arabic digit row anywhere in the UI. |
| Theme | `system` (default, follows the device) with explicit `light` and `dark` overrides in the same settings section. |
| Splash | A branded `BkdSplashScreen` while the bootstrap reads config and restores the session. |
| Onboarding | Three illustrated pages, Skip/Next/Get started, shown once and persisted. No language or digit question. |
| Auth illustrations | One SVG scene each for account creation, login and OTP verification, shared by both apps. |

## Language

- The first launch reads the device locale and applies it before the first
  frame: `AppLanguage.fromDevice(languageCode)` is `ar` only for `ar`,
  `en` for everything else. Direction follows the locale (Arabic RTL, English
  LTR); no screen sets `Directionality` by hand.
- The choice is stored per device. A later change to the phone's language does
  not switch an existing install; the user changes it in settings.
- A stored record always wins over the device. An unknown stored language falls
  back to English **without** re-running onboarding: the record proves the
  first run is done.
- Staff note: the staff app uses the same pair of locales. When S0.1 restores a
  session, do not block a restored session on onboarding or on any language
  screen — the keystore proves a prior run.

## Numbers

- `MoneyFormatter`, `DateFormatter` and `AppFormatter` are the only places a
  number becomes text. They emit Latin digits unconditionally; the old
  `NumeralSystem` setting and `withNumerals` were removed with C1.6.
- Do not call `intl`'s `NumberFormat` or `DateFormat` in a feature: the
  platform's ICU data may pick a different digit set for `ar`.
- Input is different from output: the OTP field accepts Eastern Arabic and
  Persian digits from a paste or an Arabic keyboard and normalises them to
  ASCII (`OtpCodeInputFormatter`). That is parsing, not display.
- ARB integer placeholders are rendered by the generated localisations; the
  l10n tests pin the Arabic output to Latin digits (for example
  `قبل 5 دقائق`). A new message with an `int` placeholder must be checked in
  the Arabic golden/test, not assumed.

## Theme

- Both palettes already exist: `BkdTheme.light(brand: …)` and
  `BkdTheme.dark(brand: …)`; the staff brand is `BkdBrand.staff`. A screen
  never builds its own `ThemeData` or hard-codes a colour outside the tokens.
- `themeMode` comes from the stored preference: `system` → `ThemeMode.system`,
  `light` → `ThemeMode.light`, `dark` → `ThemeMode.dark`. `system` keeps
  following the device at runtime (a device switching at sunset updates the
  app).
- The settings control is a three-way segmented switch (System / Light / Dark)
  directly under the language switch, so both preferences live in one place.
- Every new screen must be checked in both palettes. The design-system goldens
  already render the control and data surfaces in dark.

## Splash

`BkdSplashScreen` in `packages/design_system` is the one splash both apps use:

```dart
BkdSplashScreen(
  label: l10n.startup_loading,
  tagline: l10n.splash_tagline,
)
```

- It shows only the wordmark, the tagline and an indeterminate progress bar:
  no configuration, version or session value can be wrong on it.
- The background gradient and the two decorative glows come from
  `colorScheme`, so dark mode has a dark splash with no second asset.
- The entrance is a 700 ms fade/scale on the mark. Do not add a looping
  animation: the splash must settle for widget tests and for reduced-motion
  users.
- Staff adoption: mount it while the staff bootstrap restores the session
  (S0.1). Keep the three strings passed in; do not import app localisations
  into the widget.
- The Android/iOS launch screen still exists; keep its background colour equal
  to the theme surface so the hand-off to the Flutter splash is invisible.

## Onboarding

- Three pages, each `BkdIllustration` + title + explanation; Skip in the top
  row, Next/Get started at the bottom, dots with one accessibility label
  ("Page 2 of 3").
- Both Skip and Get started write `onboardingSeen: true` in one record. The
  router listens to the preferences provider, so the move to Welcome happens
  on its own.
- A deep link that arrives on a first launch keeps its validated target
  through `/onboarding?from=…` and on to Welcome/Login.
- A restored session never sees onboarding: the user already has an account and
  blocking them would strand them if app preferences were cleared but the
  keystore was not.
- Staff pages should describe the staff jobs (dashboard, sales, inventory) and
  reuse the same layout. Do not copy the customer's pages.
- Onboarding is not a language chooser; the device language is already applied.

## Illustrations

Everything is a flat, brand-palette SVG with **no baked-in text**, so the same
file serves Arabic RTL and English LTR and can be recoloured later:

| Asset | Used by |
|---|---|
| `onboarding_catalogue.svg` | Customer onboarding, page 1 |
| `onboarding_orders.svg` | Customer onboarding, page 2 |
| `onboarding_statement.svg` | Customer onboarding, page 3 |
| `auth_register.svg` | Create-account screen |
| `auth_login.svg` | Login screen |
| `auth_otp.svg` | OTP verification screen |

- Render with `BkdIllustrationView(illustration: …, height: 140–240)`. The SVG
  is excluded from semantics; pass `semanticLabel` only when the surrounding
  title does not already say the same thing.
- Files live in `packages/design_system/assets/illustrations/` and are declared
  in that package's `pubspec.yaml`. Add a new scene to the `BkdIllustration`
  enum rather than referencing a path from a screen.
- The scenes are original flat vector art drawn for this repository. Fonts in
  `assets/fonts/` are IBM Plex (SIL OFL 1.1, `OFL.txt`); no stock image with an
  unclear licence is used.

## Storage contract

One `shared_preferences` record under `bkdash.preferences`, JSON:

```json
{"language": "ar", "theme": "system", "onboardingSeen": true}
```

- One key, so a crash between writes cannot leave a half-updated pair.
- Plain storage, not the keystore: these are not secrets.
- Unknown values fall back field by field (`en`, `system`, and
  `onboardingSeen: true` for a record that predates the flag).
- An unreadable record is dropped and treated as a first launch.
- Staff note: use the same schema and key name so a future shared package can
  own it without a migration.

## First-run decision table

| Stored record | Session | Where the app lands |
|---|---|---|
| none | signed out | `/onboarding` (device language), then `/welcome` |
| none | restored | account gate/shell — no onboarding |
| present, onboarding seen | signed out | `/welcome` |
| present | restored | account gate/shell |

## Adoption status (staff)

1. **Done — preferences.** `shared_preferences` and the `preferences` feature
   (domain, store, controller, settings screen) live in
   `apps/staff/lib/features/preferences/` and use the same
   `bkdash.preferences` key and JSON schema.
2. **Done — first-run read.** `BkdashStaffApp` loads the record behind the
   splash before it chooses the onboarding or the placeholder home.
3. **Done — language and palette.** `locale` and `themeMode` are passed to
   `MaterialApp`, and `BkdSplashScreen` is the booting screen.
4. **Done — settings.** Home and More open the shared settings screen (language,
   appearance, fixed-digits note, app-lock switch and timeouts).
5. **Done — sign-in.** Login and OTP use `auth_login.svg` and `auth_otp.svg`;
   the staff app has no create-account screen.
6. **Done for the shell; goldens pending.** The staff shell, auth, onboarding and
   settings screens are covered by widget tests; no staff golden bytes exist
   yet. The Linux `goldens` workflow currently renders `packages/design_system`
   and `apps/customer` only.

## Verification (customer, this repository)

- `apps/customer/test/first_run_test.dart` — device language, onboarding pages,
  Skip/Get started persistence, deep link through onboarding, returning user.
- `apps/customer/test/features/preferences/` — record round-trip, unknown and
  legacy records, broken disk, settings screen (language, dark, light over a
  dark device, restart).
- `apps/customer/test/route_redirect_test.dart` — the `onboarding` stage and
  its `from` carry.
- `packages/l10n/test/` — Latin digits in money, dates and Arabic relative
  text.
- Goldens: `settings_ar_rtl`, `settings_en_ltr`, `welcome_dark`, plus the auth
  screens that now carry their illustrations. Golden bytes are rendered on the
  Linux CI runner (`goldens` workflow); a laptop cannot produce them.

## Verification (staff, this repository)

- `apps/staff/test/first_run_test.dart` — Arabic/English device language,
  onboarding pages, Skip/Get started persistence, returning user, restored
  session.
- `apps/staff/test/features/preferences/` — record round-trip, unknown and
  legacy records, broken disk, settings screen (language, dark, light over a
  dark device, restart, app-lock persistence).
- `apps/staff/test/features/auth/` — OTP cooldown and digit normalisation, the
  email and code steps, the role gate and the confirmed sign-out.
- `apps/staff/test/app_test.dart` — environment badge and origin, staff theme,
  diagnostics, settings entry point.
- The staff onboarding uses `staff_dashboard.svg`, `staff_sales.svg` and
  `staff_inventory.svg`, so it does not reuse the customer scenes.
- Goldens: none for the staff screens yet; this is recorded in
  [`verification/s0.1-verification.md`](../tasks/verification/s0.1-verification.md).
