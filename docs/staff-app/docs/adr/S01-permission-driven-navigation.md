# ADR S01 — Permission-driven module registry
**Status:** Proposed
## Context
26 permissions and ~125 routes; personas need different surfaces.
## Decision
A module registry filtered by claims builds navigation, home widgets and route guards; server 403 refreshes permissions.
## Consequences
No dead buttons; one place to add modules.
## Alternatives considered
Separate apps per role; static menus with disabled items.
