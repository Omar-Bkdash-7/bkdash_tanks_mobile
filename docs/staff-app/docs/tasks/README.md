# Staff app tasks
Same format and Definition of Done as `platform/docs/tasks/00-conventions.md` (see `00-conventions.md` here).

| Milestone | File | Goal | Tasks |
|---|---|---|---|
| S0 | `s0.md` | Shell, permission navigation, app lock, document UI kit | 4 |
| S1 | `s1.md` | Dashboard and home | 2 |
| S2 | `s2.md` | Customers, price lists, orders, invoices, statements | 7 |
| S3 | `s3.md` | Payments, cash sale, returns, receipts | 5 |
| S4 | `s4.md` | Inventory, stock, stocktake | 5 |
| S5 | `s5.md` | Suppliers, purchase invoices, supplier payments | 3 |
| S6 | `s6.md` | Equipment, BOMs, runs, fuel, reports | 5 |
| S7 | `s7.md` | Workers, attendance, adjustments, payroll | 5 |
| S8 | `s8.md` | Accounts, expenses, transfers, rates, reports | 5 |
| S9 | `s9.md` | User admin, audits, e2e, rollout | 5 |

Prerequisites: P0.1–P0.4, P0.9, P1.x, P2.1–P2.5 (P2.6 for cached lists). Suggested order (respects every dependency): S0 → S1 → S2.1–S2.4 (walking skeleton with the customer app) → S4.1 → S2.5–S2.7 → S3 → S4.2–S4.5 → S6 → S5 → S8.1 → S7 → S8.2–S8.5 → S9.
