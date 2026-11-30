# Platform tasks

Format identical to the backend kit: every task has **Depends on / Build / Verify / Design**. One task = one PR = one verification record in `verification/`.

| Milestone | File | Goal | Tasks |
|---|---|---|---|
| P0 | `p0.md` | Backend ready for mobile (contract, errors, FX, config, customer hardening, staging) | 9 |
| P1 | `p1.md` | Monorepo, CI, flavors, `core`, `money`, `l10n`, testing kit | 7 |
| P2 | `p2.md` | Generated client, HTTP stack, errors, auth, design system, cache, observability, release plumbing | 8 |

```
P0.1─┬─P2.1─P2.2─P2.3
P0.2─┘        └──P2.4
P0.3─ P1.5 (rate source)     P0.4 ─ P1.3, P1.5, P2.8
P1.1─P1.2─P1.3─P1.4─P1.5─P1.6─P1.7        P2.5, P2.6, P2.7 after P1.x
```
Both apps start after **P2.4 + P2.5** (C0.1 / S0.1).
