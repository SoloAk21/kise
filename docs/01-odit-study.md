# 1. Study of odit.et: features, UX and privacy

Scope: a **passive** study made on 2026-12-14 from public material only: the website
(`odit.et`, `/privacy`, `/terms`, `/security`, `/support`, `/engineering`), the Google Play
listing and Data safety page for `com.robi.odit`. No app was installed, decompiled, or
intercepted, and no account was created. Where the public material contradicts itself we
say so instead of guessing.

## 1.1 What odit is

An Android app (developer "Robi.work") that reads bank and mobile-wallet transaction SMS,
because Ethiopia has no open-banking API. The SMS are parsed, **uploaded to odit's servers**
and shown in the app and on a web dashboard (`odit.et/home`). Free on Google Play, with paid
tiers (Pro 49 ETB/month: receipt photo scanning; Max 99 ETB/month: "Ask", an AI Q&A feature).

Timeline from the site: first commit Feb 2025, Android app Apr 2025, public Jan 2026,
Google Play Jun 2026, ten million transactions by Nov 2026.

## 1.2 Functional breakdown

| Area | What odit does (per public material) |
|---|---|
| **Ingestion** | Reads SMS inbox (`READ_SMS`). Bank senders are recognised on device; matching is advertised as ~0.1 s per message. Personal numbers (`09…`, `07…`, `+251…`) are excluded on device. Some providers (Grey, Binance, Bitnob) arrive by **email**, read via optional Gmail read-only OAuth. Receipt photos parsed with Google ML Kit on device (Pro). |
| **Providers** | 41 claimed: 31 banks (CBE, Abyssinia, Awash, Dashen, Zemen, Wegagen, Coop Bank of Oromia, Hibret, Abay, Enat, Nib, …) and 10 wallets (telebirr, M-PESA, CBE Birr, Apollo, Ebirr variants, HalalPay, …). Wallets are kept apart from their parent bank. Unsupported senders can be reported with a "shake to report" flow. |
| **Parsing** | Extracts amount, direction, counterparty name, fees (service charge, VAT, the 5 % disaster levy), balance, reference. Engineering blog mentions a YAML-based pattern engine. |
| **Accounts & balances** | One running record per bank/wallet account, balances side by side. |
| **Categorisation** | Categories and "category rules" exist (privacy policy §4, §7); no UI detail published. |
| **Recurring bills** | Repeating payments detected; reminder before the next one is due. |
| **Goals** | "Goals" listed among stored data; no public feature description. |
| **Reports** | Charts and "financial insights"; a yearly "Odit Wrapped". |
| **Budgets** | Not found in any public page. |
| **Places** | Optional location pin on a payment, map view (OpenStreetMap / OpenFreeMap). |
| **AI "Ask"** | Natural-language questions over your transactions; rows are sent to Anthropic via Vercel AI Gateway. |
| **Multi-device** | Data is synced to the account and readable on the web dashboard; iPhone route through Google sign-in or a "Send to Odit" Shortcut (the homepage and support page disagree on whether an iPhone app exists). |
| **Language** | Site is English only. English/Amharic in-app support **could not be confirmed** from public material. |
| **Export** | Only as a privacy "portability request" by email, not as an in-app feature. |

## 1.3 UX / screen hierarchy (reconstructed)

Public material gives only part of this; screens marked *(inferred)* are deduced from
features, not seen.

```
Onboarding: Install → grant SMS access once → Sign in with Google/GitHub → "history builds itself"
            → sync preview: user can deselect senders before upload
Main
├── Dashboard: all accounts and balances; "Odit Dashboard Demo" image          
├── Transactions list → transaction detail (category, counterparty, place) (inferred)
├── Recurring bills / reminders (inferred)
├── Goals (inferred)
├── Ask (paid)                                                                
└── Settings
    ├── Places (map, "Delete all my places")
    ├── Help → Support chats / Shake to report
    ├── App lock (biometric)
    └── Delete account and data (30-day grace period)
Web: odit.et/home dashboard, odit.et/connect/api
```

Strong points worth keeping: zero-typing onboarding, counterparty names preserved,
fee extraction, wallets separate from banks, instant on-device matching.

## 1.4 Data and privacy audit

### Where data goes

| Data | Leaves the device? | To whom (per privacy policy / Play label) |
|---|---|---|
| Full SMS body, sender, timestamp, thread id, read status of bank messages | **Yes**, about hourly (policy §2.2). The Terms say "as they arrive". | odit servers (host and region not named; may be "outside your country") |
| Account: name, email, Google/GitHub profile | Yes | odit, Google, GitHub |
| Device id derived from `ANDROID_ID`, device name | Yes | odit |
| Gmail messages from provider senders (optional) | Yes | odit (token stored AES-256-GCM) |
| Location pins (optional) | Yes | odit; rounded point to OpenStreetMap Nominatim |
| Crash reports | Yes | Firebase Crashlytics (Google) |
| Usage events | Yes | Firebase Analytics (Google) |
| Server logs | Yes | Axiom |
| Account deletion events (email, IP) | Yes | an internal Telegram channel |
| Transaction rows when using "Ask" | Yes | Vercel AI Gateway → Anthropic; staff may read conversations |
| Web dashboard: IP, browser, pages | Yes | odit and unnamed analytics (cookies §9) |

### Findings

1. **Server-side by design.** Raw SMS bodies are stored on odit's servers. At-rest
   encryption is claimed only for the Gmail token, not for SMS or transactions.
2. **Account required.** Google or GitHub sign-in is part of onboarding.
3. **Third-party SDKs.** Firebase Crashlytics and Firebase Analytics are proprietary Google SDKs.
4. **Label vs policy.** The Play Data safety label says "No data shared with third parties",
   while the policy lists processors. Play excludes service providers from "sharing", so this
   may be technically compliant, but a user reading only the label gets a weaker picture.
   The label lists **contacts** and **phone number**; the privacy policy does not explain either.
5. **Inconsistent statements.** Sync timing (hourly vs on arrival), which plan includes Ask,
   whether an iPhone app exists, and provider counts (21 vs 41) differ between pages.
6. **Deletion.** 30-day grace period, then hard delete; logs and crash data kept up to 90 days;
   backup retention not described.
7. **Permissions** (policy §3.4): `READ_SMS`, `INTERNET`, `CAMERA`, fine+coarse location,
   `USE_BIOMETRIC`, notifications, foreground data-sync service, boot receiver.
8. **Not verifiable.** Source code is closed, so none of the above can be checked independently.
   Website tracking tags could not be checked with a text-only fetch.

## 1.5 What the replacement changes

| odit | Kise (this project) |
|---|---|
| SMS uploaded to a server | SMS parsed and stored **only on the phone** |
| Google/GitHub account | No account |
| Firebase, Axiom, Telegram, AI gateway | **No SDKs that talk to the network. No `INTERNET` permission at all.** |
| At-rest encryption not claimed | Whole-database encryption (SQLite3MultipleCiphers, 256-bit key) sealed by Android Keystore |
| Export by email request | One-tap encrypted backup and CSV export |
| Closed source | GPL-3.0, reproducible build instructions, threat model in the repo |
| Cloud sync by default | Opt-in backups to a place the user picks (phone storage, their Google Drive / Nextcloud / any storage app), encrypted with their passphrase first |

Deliberately **not** copied: web dashboard, AI chat, location pins, email ingestion, account
system. They all require a server or a network connection.
