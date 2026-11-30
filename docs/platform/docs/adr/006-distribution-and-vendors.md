# ADR 006 — Distribution channel and third-party vendors
**Status:** Proposed — **decide before P2.7/P2.8**
## Context
Defaults point to a factory in Damascus; availability of Google/Apple services, store accounts and vendors for crash/push may be restricted or change. This was not verified.
## Decision
Verify availability first (store accounts, Firebase/Sentry reachability, FCM delivery). Keep crash reporting and push behind interfaces; choose the distribution channel (stores, internal track, App Distribution, MDM, signed-APK server) and certificate-pinning policy. Push stays optional (P0.7).
## Consequences
In-app update gate (P2.8) works for every channel.
## Alternatives considered
Hard dependency on Firebase.
