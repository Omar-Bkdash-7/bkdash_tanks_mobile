# 04 — UX rules and release

## UX rules
- Arabic copy is written, not translated word-for-word; tone: polite, concrete, short. Every error says what happened and what to do.
- Prices: always show currency; estimates labelled “تقديري / Estimated”; never show rounded-away decimals incorrectly.
- Availability labels: Available / Limited / Out of stock (rule from `available` quantity; thresholds in config, not code). Out-of-stock items remain orderable only if the backend allows (**confirm**).
- Empty states offer an action (browse catalogue, order again). Pending state explains the approval process and typical timing from config.
- Notifications v1: in-app badge on Orders when status changed since last seen; push later (deep link to order).

## Release requirements (customer app)
Privacy policy and terms URLs (config) · data-safety/privacy form (email, phone, name, order history) · **in-app account deletion** (C4.4) · reviewer test account and OTP path · ar/en listing and screenshots · age rating · permissions: none beyond network (no camera/location) · distribution per platform ADR-006.

## Telemetry
No third-party analytics in v1. Crash reports and diagnostics only, PII-free, correlation ids for support.
