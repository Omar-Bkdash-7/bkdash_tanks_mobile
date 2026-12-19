# Support runbook — find a request by support code

Date: 2026-12-17. Branch `feat/staff-s9`. Task:
[`s9.md`](../tasks/s9.md) S9.5. Design:
[`04-auth-security.md`](../../../platform/docs/design/04-auth-security.md).

Use this when a staff user reports an error and sends a **support code**.

## 1. What the code is

- The support code is the request's **correlation id**: a UUID chosen by the
  app before the request leaves the phone and sent as `x-correlation-id`
  ([`correlation_id_interceptor.dart`](../../../../packages/api_client/lib/src/http/correlation_id_interceptor.dart)).
- Retries reuse the same id, so one support code covers every attempt of the
  same intent.
- The gateway reads the header (or creates an id when it is missing), returns
  it in the `x-correlation-id` response header, and puts it in the error body
  as `correlationId`. The app shows it as the support code next to the error
  and keeps the last 10 codes in **diagnostics**.
- Every gateway and domain log line inside that request carries the same
  `correlationId` field through `AsyncLocalStorage`. Async events and sagas
  started by the request can carry it further while they stay in the same
  request scope; services may also create a new correlation id for a delayed
  retry, so use the document number/id and time to follow those.
- PII is not needed to search. The logger redacts `otp`, `authorization`,
  `token`, `password`, `hash` and `secret` fields. Still treat log lines as
  internal and never paste tokens, OTPs, salaries or payment values into a
  ticket.

## 2. Ask the user for

1. The **support code** (UUID) from the error line or from **الإعدادات ← تشخيص
   التطبيق** (Settings → Diagnostics, also on Home). If the screen has several
   codes, use the one shown at the time of the failure.
2. The **time** of the failure, with the phone's time zone (allow ±10 minutes).
3. The **role account** and what they were doing (screen, action, document
   number if visible).
4. The **app line** from diagnostics: version, build, environment
   (`staging`/`prod`) and API origin. Do not ask for the OTP, password or token.
5. A diagnostics report copied with **مشاركة مع الدعم / Share with support** if
   available. It has no e-mail, token or session. Payroll and payment screens
   use `FLAG_SECURE`, so a screenshot may be blocked; use the text report.

If the support code is missing, check whether the request reached the gateway:
no code usually means a network failure before the request was sent. Ask for
the diagnostics connectivity line and try again on the same network.

## 3. Find the request in the logs

The deployment runs as Kubernetes pods with the label
`app.kubernetes.io/name=<service>` in namespace `bkdash` (production shape) or
`bkdash-staging` (staging). Only search the environment shown in diagnostics.

Set the namespace and the code once:

```bash
NS=bkdash                 # or bkdash-staging
CODE='put-the-support-code-here'
```

### Gateway first

Start with the gateway; it sees every HTTP request and logs the request
correlation id:

```bash
kubectl -n "$NS" get pods -l app.kubernetes.io/name=gateway
kubectl -n "$NS" logs -l app.kubernetes.io/name=gateway \
  --all-containers --since=30m --timestamps --prefix | grep -F "$CODE"
```

Use `--since=30m` around the reported time. If the report is older than the
available pod logs, ask the user to reproduce and capture immediately, or use
the central log store if the deployment has one.

### Domain services

A write can touch one or more services. Search every service for the same code
and time window:

```bash
for svc in gateway auth sales inventory procurement production hr finance notification; do
  echo "== $svc =="
  kubectl -n "$NS" logs -l "app.kubernetes.io/name=$svc" \
    --all-containers --since=30m --timestamps --prefix 2>/dev/null | grep -F "$CODE"
done
```

A domain service usually has the same `correlationId` on the request and RPC
log lines. If the gateway line shows a document id or `msg` such as
`gateway.domain.rpc_ready` / an error, search that document id or the exact
timestamp in the domain service to follow a delayed retry or saga that created
its own correlation id.

### Local compose / dev stack

When the report is from a local run, use the compose logs instead:

```bash
cd bkdash_backend/deploy/compose
docker compose logs gateway | grep -F "$CODE"
docker compose logs sales inventory finance hr production procurement auth | grep -F "$CODE"
```

### Reading the lines

The backend uses pino JSON lines. Look for:

- `time` (UTC), `level`, `msg`, `correlationId`;
- the HTTP error code/status or business refusal (`body_validation`,
  `forbidden`, `insufficient_stock`, `key_conflict`, …);
- the service, route or RPC method and the document id;
- for a saga, the `inventoryStatus` / `status` transition and the failure
  message from the service that rejected or retried it.

If the code appears in the gateway but not in a domain service, the request
was rejected or failed at the gateway (auth, permission, validation, rate
limit or broker). If it appears in a domain service and the state is stuck,
follow the matching backend runbook, for example:

- `bkdash_backend/docs/runbooks/invoice-stuck-confirming.md`
- `bkdash_backend/docs/runbooks/inventory-event-failed.md`
- `bkdash_backend/docs/runbooks/dlq.md`

## 4. Common staff-app failures

| Symptom / code | First check | Action |
|---|---|---|
| `invalid_token`, `expired_token`, sudden sign-out | Auth log for the code; session revoked, refresh reuse or suspension | Sign in again. If it repeats, check the user's status/permissions in Admin and auth logs |
| `forbidden` (403) | Route's permission in the gateway log and the user's claims | Admin grants the permission; the app refreshes claims after 403 |
| `rate_limited` / `otp_locked` (429) | Auth OTP log by code and account | Wait for the resend interval or request a new code from the app; do not bypass the mailbox |
| `key_conflict` / `request_in_progress` (409) | Idempotency replay log; look for the document in the pending tray | Keep the same key and check status; do not change the body and retry blindly |
| Invoice or purchase stuck `CONFIRMING` | Saga logs by document id and code; `inventoryStatus` | Use the invoice/inventory runbook; do not submit a second time |
| Production run `FAILED` inventory posting | Production run log, then inventory consumer log by run id | Use **إعادة الإرسال / Resend** on the run screen with its key; keep the failure code |
| Stocktake or payment rejected (`insufficient_stock`, `invalid_amount`, `no_price`) | Business refusal in the domain log; check the exact line/item and price list | Fix the source data in the app; 4xx business refusals release the idempotency key |
| `internal_error` / `service_unavailable` (5xx) | Gateway 5xx line plus the failing service log for the same code | Capture the log lines, escalate to engineering; retry once with the same key when the screen offers it |
| Code not found in logs | Diagnostics API origin matches this deployment? Time window right? Request ever left the phone? | Ask for a fresh reproduction with exact time; test network and VPN on the phone |

## 5. Triage and escalation

- **P1:** cannot sign in, cannot record payment/payroll, data loss, exposure
  of salary or payment data, security issue. Pause the rollout wave and page
  the engineering lead.
- **P2:** one screen or workflow is broken with a workaround. Record the
  support code, assign an owner and fix in the next build.
- **P3:** cosmetic or wording issue. Batch for the next normal release.

Include in the escalation: environment, account role (not password/token),
support code, UTC time window, gateway log line, domain service log lines,
document number/id, and the exact user action. Keep the diagnostics report
attached when available.

## 6. Privacy rules

- Do not ask for or store OTPs, passwords, tokens, full payment card data or
  salary amounts in a ticket.
- Payroll, payments, cash sale and statement screens are protected by
  `FLAG_SECURE`; do not disable it to get a screenshot. Use diagnostics text
  or log lines.
- The diagnostics export contains only app/build, environment, API origin,
  contract version, connectivity, timestamp and support codes. It must stay
  free of e-mail, name, phone, token and session; if a report contains any of
  those, treat it as an incident.
