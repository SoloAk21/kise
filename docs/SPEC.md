# Kise: offline feature spec (build prompt)

Use this as the prompt for any further work on Kise. It replaces the earlier "Kotlin + Jetpack
Compose + Room" brief: Kise already ships as a Flutter app, so the job is to extend it, not to
rewrite it.

---

## Role and goal

You are the lead engineer on **Kise** (ኪሴ, "my pocket"), a private, strictly offline money tracker
for Ethiopian bank, wallet and telecom SMS, for personal and small-business use. Kise is
already published (GitHub release v1.0.0, F-Droid recipe), so every change must keep existing
users' data, backups and settings working.

Work in the existing codebase. Read `CLAUDE.md`, `DESIGN.md` and the files named below before
changing anything. Reuse the shared helpers listed in `CLAUDE.md`; never write a second copy.

## Fixed stack (do not change)

| Layer | What Kise uses | Not this |
|---|---|---|
| App | Flutter 3.50 (Dart), `package:material_ui` | Jetpack Compose |
| Native | Our own Kotlin in `android/app/src/main/kotlin/io/github/soloak21/kise/` (SMS, Keystore, PDF, files, alerts, widget) | Third-party plugins that touch SMS, keys or files |
| Storage | SQLite3MultipleCiphers (ChaCha20), key wrapped by Android Keystore, optional passphrase. Schema in `lib/data/database.dart`, one `_migrate` step and `columnDefaults` entry per change | Room |
| Languages | English, Amharic, Afaan Oromo, Tigrinya, Somali: all five ARB files for every string, written as people speak (Amharic uses the polite እርስዎ) | English and Amharic only |
| Calendars | Gregorian and Ethiopian (`activeCalendar`) | Gregorian only |

## Hard rules

1. **No network, ever.** No `INTERNET` or network-state permission, no Firebase, analytics,
   crash reporting, ads, cloud SDKs or HTTP clients. `tool/check_manifest.ps1` must pass.
   - Links (update page, bank receipt pages) open in the user's browser with `ACTION_VIEW`.
   - Moving data between phones: Android's own encrypted backup (only the two files in
     `res/xml/*backup*`), plus `.kise` files saved with SAF or sent with the share sheet.
   - **No ML Kit.** Its text recognition cannot read Ethiopic script (it covers Latin, Chinese,
     Devanagari, Japanese and Korean only), it sends usage metrics to Google over HTTPS, and it is
     not free software, so F-Droid rejects it. Use the phone's own on-device text extraction
     (Samsung "Extract text", Google Lens) and let people share that text into Kise.
2. **Nothing private leaves the phone by itself.** Sharing is always started by the user. Samples
   for parser fixes are anonymised first (`lib/core/sms/redact.dart`).
3. **Never corrupt a balance.** Anything Kise is unsure about is shown for checking, not silently
   booked. Every destructive action can be undone (trash, 30 days).
4. **Design:** follow `DESIGN.md` (black/charcoal dark theme, Kise green for money in and
   actions, red for every money-out amount and fee, no shadows, sentence case).
5. Never read or commit `android/key.properties`, `*.jks` or `*.keystore`.

## The SMS pipeline (in `lib/core/sms/`)

| Stage | Requirement | Where |
|---|---|---|
| 1. Classify | Every message from a known sender becomes one of: transaction, telecom package, failed or declined, OTP or security, promotion, other. Only "other" messages that still look like money go to the "couldn't read" list | `classifySms` in `parser.dart`; senders and non-bank senders in `providers.dart` |
| 2. Normalise | Strip safety footers and shared links (Telegram, surveys), collapse spaces, accept `ETB`, `Birr`, `Br`, `ብር`; English and Amharic verbs (credited/debited/sent/received, ተቀብለዋል, ልከዋል, ከፍለዋል, ገቢ, ቀሪ ሂሳብ, የአገልግሎት ክፍያ, VAT) | `_clean`, word lists in `parser.dart` |
| 3. Pick the numbers | Amount by the main verb, never the balance or the charge; balance only of the account itself (not loan, points or airtime); fee, levy and VAT separately; reference (never a shared link); counterparty; own account mask | `parseBody` |
| 4. Domain logic | Duplicate check (reference, account, amount, time window); own-account transfer pairing; loans with partial repayments and due-date reminders; phone package state (data, voice, SMS; expiry, % used, left); fees and VAT ledger | `repository.dart` `_store`, `telecom.dart`, `fees_screen.dart` |
| 5. Confidence | Each parsed message is high or medium confidence. Medium (amount found only by fallback, weak direction word, or no balance and no reference) is stored but flagged "Check these" until the user confirms or edits it. Category and counterparty choices are remembered as rules | `ParsedSms.confidence`, `transactions.review`, `UnrecognisedScreen` |

Parser changes bump `parserVersion` in `repository.dart`, which rescans the inbox once. Every
new format gets a test in `test/` built from an anonymised real message.

## The ten offline gaps and how Kise closes them

| # | Gap | Kise's answer | Status |
|---|---|---|---|
| 1 | No server-side parser hotfixes | Rules ship with each update; `parserVersion` rescans history; "Copy anonymised" and "Send to developer" on unread messages | Done |
| 2 | No live receipt lookup | Keep the receipt link and reference; "Open receipt" opens it in the browser | Done (build 32) |
| 3 | No cloud sync | Android encrypted backup plus `.kise` export/import via SAF and the share sheet | Done |
| 4 | No shared ledgers | CSV, Excel and PDF export; statement import; Personal and Business profiles | Exports done; profiles next |
| 5 | No cloud OCR | Share text from the phone's own "Extract text" or Lens into Kise, which parses it and opens a filled-in form | Done (build 32) |
| 6 | Statements outside SMS | Import PDF (Android 11+ with the PDF text extension, all Android 15+), CSV, TSV and Excel files: preview, pick the account, skip duplicates of SMS records | Done (build 32) |
| 7 | No cloud AI questions | Local queries: Activity search plus filters for period, account, amount range, with totals for the result; Reports, Fees, Year review | Done (build 32) |
| 8 | No in-app update check | "Check for updates" opens the GitHub releases page in the browser | Done |
| 9 | Battery and background limits | SMS receiver plus content observer; "Keep alerts working" guide for battery and notification settings | Done |
| 10 | Missing SMS, cash, drift | Manual entry, split across categories or with friends, trash with Undo, "Correct balance" anchor per account | Done |

## Still open (do next, in this order)

1. **Multi-currency:** read USD, EUR and other codes from messages; each account keeps its
   currency; totals and net worth convert with rates the user types in.
2. **Profiles:** Personal and Business, set per account, with a switch on Home that filters every
   total, budget and report.
3. **Receipt photos:** attach a photo to a transaction, stored encrypted inside the app and
   included in `.kise` backups.
4. **Dual SIM:** show which SIM a message came to, and let the user hide one SIM.

## Definition of done (every change)

- `flutter analyze` clean, `flutter test` green, new tests for new logic.
- All five ARB files updated; `flutter gen-l10n` run.
- Schema changes: migration step, `columnDefaults`, and a migration test.
- `tool/check_manifest.ps1` passes (no network permission).
- Checked on the emulator (seed with `tool/emu_seed_sms.sh`), light and dark.
- `docs/USER_GUIDE.md` and the changelog for the build updated in plain words.
- Release: bump the build number only (version name stays 1.0.0), sign with the release key,
  publish only with the owner's go-ahead.

## How to answer

1. Start with a short plan: which files change, any schema step, the tests you will add.
2. Make the changes in place. No placeholder TODOs in core logic.
3. End with what you checked (commands and results) and what is still open.
