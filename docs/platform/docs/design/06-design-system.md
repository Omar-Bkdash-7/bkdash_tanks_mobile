# 06 — Design system

## Principles
Arabic-first and RTL-native · data-dense but calm (ERP users scan numbers) · one-handed reachability for primary actions · every state designed (loading, empty, error, offline, forbidden, processing) · accessible by default.

An amount is LTR data inside an RTL screen: it is bidi-isolated, so `-1,250.00` keeps its minus on the left. The page sits one step below the cards; a screen never picks its own surface colour.

## Tokens (`packages/design_system`)
| Group | Rule |
|---|---|
| Colour | Semantic roles (surface, onSurface, primary, success, warning, danger, info, money-positive/negative, status colours per document state) for light and dark; WCAG AA contrast checked in tests; never colour alone (icon/text too) |
| Identity | One mark drawn in code (`BkdBrandMark`), never a bitmap asset: the customer and staff builds share it and it inherits the brand colour |
| Type | One bundled OFL Arabic-capable family (candidates: IBM Plex Sans Arabic, Noto Sans Arabic) + matching Latin; scale: display / title / body / label / numeric (tabular figures for amounts) ; line height tuned for Arabic diacritics; final pick in P2.5 after on-device rendering test |
| Spacing | 4-pt grid (4, 8, 12, 16, 24, 32) |
| Shape/elevation | 3 radii, 3 elevations; Material 3 |
| Shadow | `BkdShadows.card/floating`: a soft shadow in light, a hairline border in dark, where a shadow reads as a smudge |
| Motion | ≤ 200 ms for transitions, a continuous 1.4 s sweep for the skeleton shimmer, respects “reduce motion” |
| Touch | ≥ 48×48 dp targets |

## Components (each with goldens ar/en × light/dark × text scale 1.0/1.3/2.0)
Buttons (primary, secondary, destructive, loading, **idempotent** button) · Text/Money/Quantity/Rate fields · Search bar (debounced) · Segmented/currency switch · List tile / card / key-value row · Status chip + document timeline · Badges (stock, count) · Section header · Bottom sheet / dialog / **reason dialog** (typed reason for cancel/void/reject) · Empty / Error (with retry + support code) / Offline / Forbidden / Skeleton states · Paged list with footer loader and pull-to-refresh · Document header (number, status, version) · Currency/FX strip · `ProcessingBanner` (saga polling) · Snackbar policy (success transient, errors persist until dismissed or retried) · `BkdStatCard` (label, tabular value, unit, trend) and `BkdAmount` (direction-coloured, isolated amount) for the dashboard and every summary.

## State rules
Every async screen renders through `AsyncValueView`: shimmering skeleton on first load (no spinners that shift layout), stale data kept visible during refresh with a subtle indicator, error with retry and support code, empty with a next action, forbidden with “ask an administrator”.

## Accessibility
Semantic labels in the active language; logical focus order in RTL; text scaling to 2.0× without clipping on primary flows (goldens at 1.0/1.3/2.0); screen-reader announcements for async completion (e.g. “Invoice confirmed”) and inline document errors; custom document widgets (line editor, pending-submission tray, processing banner, paged-list footer, document scaffold) covered by semantics tests, with `tool/check_semantics.dart` requiring a `semanticsLabel` on every progress indicator and a `tooltip` on every icon button; haptics for scan success/failure; colour-blind-safe status palette.

## Adaptive layout
Phones are the target. Components use breakpoints (compact < 600 dp, medium ≥ 600 dp) so the staff app can use a two-pane master/detail on tablets later without rewrites. No hard-coded widths.

## Gallery
`packages/design_system/example` is a runnable gallery of every component and state (used for goldens and reviews). The golden gallery opens with an **overview** screen — brand lockup, month sales, stat cards, recent invoices — because a review should first see the product, then the parts; every sheet carries the brand header for the same reason.
