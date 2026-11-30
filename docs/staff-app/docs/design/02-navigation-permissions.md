# 02 — Navigation and permissions

## Module registry
Each module declares `id`, icon, label (ar/en), `requiresAny: Set<Permission>`, routes, and home widgets. Navigation is built from the registry filtered by the user’s `permissions` claim (ADMIN sees all).
Bottom bar (max 5, adaptive): **Home · Sales · Inventory · Production · More**. “More”: Procurement, HR, Finance, Admin, Settings. A module with no visible permission is absent, not disabled.

| Module | Visible when (any of) | Key actions gated by |
|---|---|---|
| Home/Dashboard | any (dashboard card needs `reports:read`) | per card |
| Sales | `sales:read` | create/edit `sales:write`; pay `sales:pay`; void `sales:void`; price override `sales:override-price`; credit override `sales:override-credit` |
| Inventory | `inventory:read` | items/categories/stocktake `inventory:adjust` |
| Production | `production:read` | write `production:write`; costs `costs:read` |
| Procurement | `procurement:read` | write `procurement:write`; pay `procurement:pay`; costs `costs:read` |
| HR | `hr:read` | write `hr:write`; approve `payroll:approve`; pay `payroll:pay` |
| Finance | `finance:read` or `reports:read` | write `finance:write`; rates `rates:write` |
| Admin | `users:manage` or role ADMIN | users, permissions |

## Gating rules
1. UI gating uses claims; **the server stays authoritative**: every 403 shows a “not allowed” state (not a crash) and triggers a silent `GET /auth/me` to refresh permissions.
2. Fields that expose costs (`costs:read`) are omitted, not blurred, when the claim is missing.
3. Deep links (e.g. notification → order) check the permission before navigating.
4. Permission presets (admin UI) are convenience only; the saved list is what counts.
5. Role/permission change mid-session: refresh on resume and after 403; offer re-login if claims shrink.

## Home
Role-aware home: KPI cards (S1.1), action queue (orders `REQUESTED`, customers `PENDING_APPROVAL`, drafts), quick actions (New invoice, Record payment, Cash sale, Stock check, Attendance) each shown only with its permission.
