# ADR S01 — Permission-driven module registry

**Status:** Accepted (2026-12-09), by S0.2.
**Date:** 2026-12-09.
**Evidence:** [`design/02`](../design/02-navigation-permissions.md),
[`verification/s0.2-verification.md`](../tasks/verification/s0.2-verification.md),
and `apps/staff/test/features/navigation/`.

## Context

The staff app has 26 permissions and roughly 125 routes spread across sales,
inventory, production, procurement, HR, finance, administration and reports. A
persona is a role plus a permission set, not a screen set: a sales clerk, a
warehouse operator, a production supervisor, procurement, HR, finance, a
reports reader and a staff user manager each need a different surface on the
same build. The permissions arrive in the access token's claims and can change
while the app is installed; `GET /auth/me` is the server's current answer.

Two failure modes must be avoided. A static menu with disabled items tells a
warehouse user about Sales screens they cannot enter, and a missing tab on a
deep link must not become a crash or a silent redirect Home. A menu computed in
one widget and a guard computed in another will eventually disagree.

## Decision

1. **One registry is the source of truth.** `StaffModule` declares the module id,
   root route, icon, `requiresAny` permission set and whether it is primary.
   The ordered `staffModules` list is the only place a module is added. The
   bottom bar, More list, home cards and route guard derive from it through
   `visibleModules`, `primaryModules`, `moreModules` and
   `requiredPermissionsFor`.
2. **A missing permission means absent, not disabled.** A module the claims do
   not allow is not rendered as a greyed tab. The warehouse account sees
   Home · Inventory · More; the administrator sees Home · Sales · Inventory ·
   Production · More.
3. **Admin is implicit.** `Permissions.canAny` treats the admin role as holding
   every permission, so the registry has no second admin list and cannot drift
   from the permission model.
4. **More is always offered.** It holds Settings and sign-out even for an
   account whose only module is Home, so it is not itself permission-gated.
5. **The guard and the server both enforce.** The registry decides what is
   visible; the server stays authoritative for every action. A 403 goes through
   one path — silent `GET /auth/me`, then `/not-allowed?from=<attempted route>` —
   and its Retry re-reads the claims. A failed refresh keeps the token's claims
   and reports the network failure rather than inventing a denial.
6. **Deep links use the same gate.** A signed-out target is validated and
   carried through login/onboarding; once the shell opens it is checked with
   `requiredPermissionsFor`. Only signed-in shell routes are accepted as a
   `from` target; auth screens, explanation screens, absolute URLs and
   scheme-relative URLs are refused.
7. **The role gate precedes the registry.** A customer session never sees a
   staff module, even if the token carries a listed staff permission; it lands
   on the staff-only explanation and can sign out.

## Consequences

- Adding a module is one registry entry plus its routes; every surface follows.
- The persona matrix can be tested as pure data: ten permission sets against
  literal expected visible, primary and More lists, without a router or network.
- A stale menu is possible until the next `/auth/me` (bootstrap, resume, 403 or
  Retry); this is accepted because the server still refuses the action and a
  network blip must not empty the navigation.
- Every non-Home route must declare a gate; a test enforces that rule so a new
  module cannot ship unguarded.
- The bottom bar's branch index is not the destination index; the shell maps
  them explicitly and must keep that map in step with the router branches.
- A 403 is an explanation outcome, not a crash and not a logout; the app cannot
  get stuck on an explanation once the session is usable.

## Alternatives considered

- **Separate apps per role.** Rejected: distribution, signing and release cost
  multiply, and most code is shared.
- **Static menus with disabled items.** Rejected: it advertises inaccessible
  features and produces dead-looking buttons; design/02 explicitly asks for
  absence.
- **Server-driven navigation.** Rejected for v1: there is no menu endpoint, and
  the app must render the first frame from the token's claims. A server menu
  would add a network dependency and a second source of truth; `GET /auth/me`
  already supplies the claims.
- **Guard only on the server.** Rejected: the app needs a screen that explains
  the refusal and a menu that matches it; a raw 403 is not a UX.
- **Infer the module from the first refusal.** Rejected: that makes a request
  the app knows will fail, and the refusal for a missing permission is
  indistinguishable from other 403s until the claims are re-read.
