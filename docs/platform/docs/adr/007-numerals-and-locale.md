# ADR 007 — Device language and fixed Latin digits
**Status:** Accepted (revised 2026-12-08; supersedes the 2026-11 "Arabic default, explicit numeral setting" draft)

## Context
ICU/platform defaults for Arabic digits vary, and the first prototype asked every
new user to choose a language and a digit row before they could see the app.
Both questions are avoidable: the device already knows its language, and prices
that render as `١٢٣` on one phone and `123` on the next are a support problem
rather than a feature.

## Decision
- The UI ships Arabic and English. The **first launch follows the device
  language** (`ar` for an Arabic device, English otherwise) and the build picks
  the matching locale and direction before the first frame.
- The user can change the language later from the settings section; the stored
  choice then wins over the device.
- **Digits are always Latin `0-9`, in every language.** There is no numeral
  preference and no Eastern Arabic digit row in the UI. Only `MoneyFormatter`,
  `DateFormatter` and `AppFormatter` render numbers; they emit Latin digits
  unconditionally.
- Input is exempt: an OTP or phone field normalises Arabic-Indic/Persian digits
  to ASCII, because the API only accepts ASCII digits.
- The theme follows the device by default (`system`); light and dark are
  explicit overrides in the same settings section.

## Consequences
- No first-run language or digit chooser; onboarding explains the product only.
- No direct `NumberFormat`/`DateFormat` calls in features, or the platform may
  reintroduce localised digits.
- A stored record with an unknown language/theme falls back to English/system
  and does not re-run onboarding.

## Alternatives considered
- Locale-default digits: rejected, differs per device and ICU version.
- Asking for language and digits on first launch: rejected, two questions for a
  choice the device already makes, and it blocks the first screen.
