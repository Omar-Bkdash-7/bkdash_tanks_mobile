# C5.5 — Store readiness pack

Date: 2026-12-13. Branch `feat/c5-hardening-release`. Task: [`c5.md`](../tasks/c5.md)
C5.5. Design: [`04-ux-release.md`](../design/04-ux-release.md), [`08-quality-ci-release.md`](../../../platform/docs/design/08-quality-ci-release.md).
Distribution: [ADR-006](../../../platform/docs/adr/006-distribution-and-vendors.md) —
a signed APK served by the factory, not a store listing. The Play assets below
are still written because ADR-006 may change and because the same answers are
needed for any public channel.

## What is ready, and what is not

| Item | Where it lives | State |
|---|---|---|
| Listing copy, Arabic and English | this file, [§1](#1-listing-copy) | Draft, ready for review |
| Screenshot shot list and capture procedure | this file, [§2](#2-screenshots) | Plan only; no production build has been screenshot |
| Privacy policy | this file, [§3](#3-privacy-policy-draft), and [`privacy-policy-ar.md`](privacy-policy-ar.md) | Draft for legal review; no public URL |
| Data-safety answers | this file, [§4](#4-google-play-data-safety-answers) | Answers mapped to the code |
| Account deletion | [C4.4 record](../tasks/verification/c4.4-verification.md) | Built in the app; the server anonymises on `auth.user.deleted.v1` |
| Age rating | this file, [§5](#5-age-rating) | Answers ready; no questionnaire submitted |
| Permissions | `apps/customer/android/app/src/main/AndroidManifest.xml` | `INTERNET` only; backup disabled |
| Reviewer account and OTP path | this file, [§6](#6-reviewer-account-and-otp) | Procedure written; no staging host or mailbox exists |
| Release notes | this file, [§7](#7-release-notes) | Draft for `0.1.0` |

The app is a business ordering tool. It has no ads, no third-party analytics,
no user-generated content, no chat, no camera and no location access. Those
facts drive most of the answers below.

## 1. Listing copy

### English

- **App name:** Bkdash
- **Short description (80 characters):**
  `Wholesale prices, orders and statements for Bkdash customers.`
- **Full description:**

  > Bkdash is the ordering app for wholesale customers of the Bkdash factory.
  >
  > Browse the catalogue at the price list the factory assigned to your shop,
  > see the quantity breaks and today's availability, and place an order for
  > pickup or delivery. Follow each order from requested to confirmed, and
  > read your statement and balance in the currency you choose.
  >
  > Sign in with a one-time code sent to your e-mail; there is no password to
  > remember. New accounts are activated by the factory after a short review.
  >
  > The app shows prices as estimates until the factory confirms an order; it
  > never takes payment.

- **What's new (0.1.0):** first release — registration and approval, catalogue
  with your price list, cart and checkout, orders and statuses, statement, and
  in-app account deletion.

### Arabic

- **اسم التطبيق:** بكداش
- **الوصف المختصر:**
  `أسعار الجملة والطلبات وكشف الحساب لعملاء بكداش.`
- **الوصف الكامل:**

  > تطبيق بكداش لعملاء البيع بالجملة في مصنع بكداش.
  >
  > تصفّح الكتالوج بأسعار قائمة الأسعار التي خصّصها المصنع لمتجرك، واطّلع على
  > شرائح الكمية والمتاح اليوم، ثم أنشئ طلبك للاستلام أو التوصيل. تابع كل طلب
  > من «مطلوب» حتى «مؤكّد»، واقرأ كشف حسابك ورصيدك بالعملة التي تختارها.
  >
  > سجّل الدخول برمز يُرسل إلى بريدك الإلكتروني، دون كلمة مرور. يفعّل المصنع
  > الحسابات الجديدة بعد مراجعة قصيرة.
  >
  > يعرض التطبيق الأسعار تقديرية حتى يؤكد المصنع الطلب، ولا يقبض أي مبلغ.

- **الجديد في 0.1.0:** الإصدار الأول — التسجيل والموافقة، الكتالوج بقائمتك،
  السلة والدفع، الطلبات وحالاتها، كشف الحساب، وحذف الحساب من داخل التطبيق.

The name in the launcher is `Bkdash` for `prod`; the `dev` and `staging`
flavors add a suffix (`Bkdash Dev`, `Bkdash Staging`). The Arabic app title in
the interface is `بكداش`; Android shows the `resValue` launcher name, so a
fully Arabic launcher label needs a per-locale `resValue` or `values-ar`
override before a public Arabic listing.

## 2. Screenshots

Six screens, each in Arabic (right-to-left) and English, light theme, with a
demo account whose name is not a real customer:

| # | Screen | What it must show |
|---|---|---|
| 1 | Welcome | The two actions and the language switch |
| 2 | Catalogue | Two priced items, a quantity break, availability |
| 3 | Cart | One line, the estimated total and the checkout action |
| 4 | Checkout | Pickup/delivery, the estimate label and the note field |
| 5 | Orders | A confirmed order beside a requested one |
| 6 | Statement | A balance and at least two ledger lines |

Phone shots: 1080 × 1920 or larger, 16:9 or taller. Tablet shots (optional for
the direct-APK channel, required for a Play tablet listing): 7" 1200 × 1920 and
10" 1600 × 2560. No status bar with a real phone number, no debug banner, no
environment badge, no test data that names a person.

Capture procedure on the reference phone (after a `prod` or `staging` build is
installed and signed in):

```powershell
adb exec-out screencap -p > screenshots\en\05-orders.png
```

Switch the app language in Settings, repeat, and name the files
`<locale>\<nn>-<screen>.png`. A screenshot is only listing-ready when it comes
from a release build; the `dev` badge must not appear.

**Not done here:** no release build with production data exists on this host,
and the only connected device has the `dev` flavor. The shot list is complete;
the images are not.

## 3. Privacy policy (draft)

The Arabic policy is in [`privacy-policy-ar.md`](privacy-policy-ar.md). The
English text follows. Both are drafts for legal review, and the angle-bracket
placeholders must be replaced before publication.

**Bkdash customer app — privacy policy**
Last updated: `<date>`

**Who we are.** `<legal entity>`, `<address>`, Damascus, Syria (`<registration
number>`), is the controller of the data described here. Questions and requests:
`<privacy@bkdash.example>`.

**What we collect.**
- Account: name, e-mail address, phone number, business name and delivery
  address, and the price list the factory assigns to your account.
- Orders: the items, quantities, prices, delivery or pickup choice, notes and
  statuses of the orders you place, and the invoices and payments the factory
  records against them.
- Statement: the ledger entries and balances derived from those orders.
- Sign-in: your e-mail address, a one-time code, and session tokens. The tokens
  are stored encrypted on the device; the code is single-use and short-lived.
- Diagnostics: if crash reporting is enabled, a crash report with the app
  version, device model, operating-system version and a stack trace. Reports are
  scrubbed of tokens, codes, e-mail addresses, phone numbers and passwords
  before they leave the app.

We do not collect your location, contacts, camera, microphone or photos, and we
do not use advertising or third-party analytics.

**Why we use it.** To create and approve your account; to show your prices,
availability and statement; to take, confirm and deliver orders; to keep the
factory's financial records; to keep your session secure; and to find and fix
crashes.

**Legal bases.** Performance of our contract with your business, our legitimate
interest in keeping the service secure and the records accurate, and consent
where the law requires it (for example, crash reporting where consent is the
applicable basis). You can ask us to stop crash reporting by writing to
`<privacy@bkdash.example>`.

**Sharing.** We do not sell data. We share it only with service providers that
host the service and deliver e-mail, under instructions that limit them to
those tasks, and with authorities when the law requires it. `<processor list>`.

**Retention.** Account data is kept while the account exists. Orders, invoices,
payments and statement entries are financial records and are kept for
`<retention period>` after the last transaction, in a form that no longer
identifies you after deletion. One-time codes expire within minutes; expired
sessions are discarded.

**Deletion.** You can delete your account in the app: Account → Delete account.
We verify the request with a one-time code. Deletion is refused while the
account has an unsettled balance or open orders; the app names the reason and
the next step. On deletion we anonymise your name, e-mail, phone and address,
revoke every session, and keep the financial records without your identity. You
can also write to `<privacy@bkdash.example>`.

**Security.** Traffic uses HTTPS. Session tokens live in the platform's
encrypted storage. Access to the factory's systems is limited to staff who need
it. No system is perfectly secure; tell us at `<security@bkdash.example>` if you
find a problem.

**Children.** The app is for businesses and is not directed at children under
`<16>`.

**Changes.** We will announce a material change in the app before it takes
effect. The date at the top is the current version.

## 4. Google Play data-safety answers

The table is what the Play Console form asks; the "Evidence" column is why the
answer is defensible from this repository.

| Data type | Collected | Shared | Purpose | Evidence |
|---|---|---|---|---|
| Name | Yes | No | Account, order | `/me`, registration |
| E-mail address | Yes | No | Sign-in, order contact | OTP flow |
| Phone number | Yes | No | Account, delivery contact | registration, `/me` |
| Address | Yes | No | Delivery | checkout |
| Purchase history | Yes | No | Orders, statement, support | `/me/orders`, `/me/statement` |
| App crash logs | Optional | No | Diagnostics | `packages/observability`, redactor; off until Firebase exists |
| Device or other IDs | No | — | — | no analytics SDK; Crashlytics reports carry the app version and model only |
| Location, contacts, photos, camera, microphone | No | — | — | manifest has `INTERNET` only |

- **Is data encrypted in transit?** Yes — release builds refuse cleartext
  (`network_security_config` is debug/profile only).
- **Can users request deletion?** Yes — in-app Account → Delete account, plus a
  written request to the privacy address.
- **Is data collected by a third party?** No analytics or ads. The mail
  provider and hosting are processors, not collectors for their own purposes.
- **Data-safety form status:** not submitted; there is no Play Console account
  (ADR-006).

## 5. Age rating

Answers for the IARC questionnaire (Play) or the equivalent on another channel:

| Question | Answer |
|---|---|
| Violence, blood, sexual content, nudity, profanity, drugs, gambling | No |
| User-generated content or chat | No |
| Users can interact or share location | No |
| Ads or in-app purchases | No |
| Data collection from children | No; the app is a business tool |
| Expected rating | Everyone / 3+ / PEGI 3 |

**Not done here:** no questionnaire was submitted, because no store account
exists.

## 6. Reviewer account and OTP

The app has no password: a reviewer needs (a) an approved customer account and
(b) a way to read the one-time code without owning the customer's mailbox.

**Account.** Create the account through the app with a reviewer address on the
factory's test domain (for example `reviewer@bkdash.example`), then approve it
with an account holding `sales:write`:

```
POST /v1/customers/{id}/approve
{ "type": "wholesale", "priceListId": "<review price list id>" }
```

The local C5.4 journey performs exactly this sequence (register → approve →
sign in); see [the C5.4 record](../tasks/verification/c5.4-verification.md).

**OTP, without a real mailbox.** The notification service delivers the code to
the deployment's SMTP sink. On staging that is a Mailpit-compatible mailbox
with its own web interface. The release engineer gives the reviewer:

1. the staging mailbox URL and a read-only credential,
2. the reviewer account address,
3. the note that the code arrives within seconds and expires in
   `<code ttl>` minutes.

The reviewer opens the mailbox in a second tab, requests the code in the app,
reads it, and signs in. A mailbox the reviewer cannot reach is a failed review;
the fallback is a screen-share with release engineering, never a fixed code
(the auth service has no bypass, and none is wanted in a build that ships).

**Not ready here:** the repository has no staging host, no Mailpit credential,
and P0.9 is still partial (see `p0.md`). The procedure is written and locally
proven through Mailpit; it has not been walked on staging.

## 7. Release notes

`0.1.0` draft, to be confirmed at tagging:

- First customer release: register and sign in with an e-mail code, wait for
  factory approval, browse your price list, place pickup or delivery orders,
  follow their status, read your statement, delete your account.
- Arabic and English, right-to-left layout, light and dark themes.
- No payments in the app; the factory confirms every price.

## Checklist before a public listing

- [ ] Legal review of both privacy policies and the retention period.
- [ ] Publish the privacy URL and the account-deletion URL on the factory site.
- [ ] Replace every `<placeholder>` and publish the processor list.
- [ ] Capture release-build screenshots in both languages, phone and tablet.
- [ ] Submit the data-safety form and the age-rating questionnaire.
- [ ] Create the reviewer account on staging, expose the mailbox to the
      reviewer, and walk the OTP path once.
- [ ] Confirm the Arabic launcher name.
